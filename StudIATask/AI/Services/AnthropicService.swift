import Foundation

enum ChatChunk {
    case text(String)
    case toolUse(ToolUseBlock)
    case done
}

struct ToolUseBlock: Sendable {
    let id: String
    let name: String
    let input: [String: Any]
}

@MainActor
final class AnthropicService {
    static let shared = AnthropicService()
    private init() {}
    private let apiURL = "https://api.anthropic.com/v1/messages"
    var hasAPIKey: Bool {
        guard let key = KeychainService.load(key: "api_key") else { return false }
        return !key.isEmpty
    }
    func setAPIKey(_ key: String) {
        try? KeychainService.save(key: "api_key", value: key)
    }
    func deleteAPIKey() {
        KeychainService.delete(key: "api_key")
    }
    func sendMessage(
        system: String,
        messages: [[String: Any]],
        tools: [[String: Any]]
    ) async throws -> AsyncThrowingStream<ChatChunk, Error> {
        guard let apiKey = KeychainService.load(key: "api_key"), !apiKey.isEmpty else {
            throw NSError(domain: "AnthropicService", code: 401,
                          userInfo: [NSLocalizedDescriptionKey: "API key not set."])
        }
        guard let url = URL(string: apiURL) else {
            throw NSError(domain: "AnthropicService", code: 0,
                          userInfo: [NSLocalizedDescriptionKey: "Invalid API URL."])
        }
        var body: [String: Any] = [
            "model": "claude-sonnet-4-6",
            "max_tokens": 8192,
            "stream": true,
            "system": system,
            "messages": messages
        ]
        if !tools.isEmpty { body["tools"] = tools }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("2023-06-01",       forHTTPHeaderField: "anthropic-version")
        request.setValue(apiKey,             forHTTPHeaderField: "x-api-key")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        if let http = response as? HTTPURLResponse, http.statusCode != 200 {
            var bodyText = ""
            for try await byte in bytes { bodyText += String(UnicodeScalar(byte)) }
            throw NSError(domain: "AnthropicService", code: http.statusCode,
                          userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode): \(bodyText)"])
        }
        return AsyncThrowingStream<ChatChunk, Error> { continuation in
            Task {
                var toolId    = ""
                var toolName  = ""
                var toolJSON  = ""
                var inTool    = false
                do {
                    for try await line in bytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        let jsonStr = String(line.dropFirst(6))
                        guard let data = jsonStr.data(using: .utf8),
                              let obj  = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                              let type = obj["type"] as? String else { continue }
                        switch type {
                        case "content_block_start":
                            if let block = obj["content_block"] as? [String: Any],
                               (block["type"] as? String) == "tool_use" {
                                toolId   = (block["id"]   as? String) ?? ""
                                toolName = (block["name"] as? String) ?? ""
                                toolJSON = ""
                                inTool   = true
                            }
                        case "content_block_delta":
                            if let delta = obj["delta"] as? [String: Any] {
                                let deltaType = delta["type"] as? String
                                if deltaType == "text_delta",
                                   let text = delta["text"] as? String {
                                    continuation.yield(.text(text))
                                } else if deltaType == "input_json_delta",
                                          let partial = delta["partial_json"] as? String {
                                    toolJSON += partial
                                }
                            }
                        case "content_block_stop":
                            if inTool {
                                let parsed = (toolJSON.data(using: .utf8)
                                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }) ?? [:]
                                continuation.yield(.toolUse(ToolUseBlock(id: toolId, name: toolName, input: parsed)))
                                inTool = false
                            }
                        case "message_stop":
                            continuation.yield(.done)
                            continuation.finish()
                            return
                        default:
                            break
                        }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
}
