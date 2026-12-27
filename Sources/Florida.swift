import Foundation

// Queries the public FLHSMV inquiry form. Not an official API: it can change or block requests.
// Request format follows github.com/90Justin/fl-plate-checker (MIT).
func checkFlorida(_ plate: String) async throws -> Bool {
    let url = URL(string: "https://services.flhsmv.gov/MVCheckPersonalPlate/")!
    let session = URLSession(configuration: .ephemeral)
    func page(_ request: URLRequest) async throws -> String {
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return String(decoding: data, as: UTF8.self)
    }
    func capture(_ pattern: String, in html: String) throws -> String {
        let regex = try NSRegularExpression(pattern: pattern, options: [.caseInsensitive, .dotMatchesLineSeparators])
        guard let m = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              let r = Range(m.range(at: 1), in: html) else { throw URLError(.cannotParseResponse) }
        return String(html[r])
    }
    let first = try await page(URLRequest(url: url))
    var fields = ["ctl00$MainContent$btnSubmit": "Submit",
                  "ctl00$MainContent$txtInputRowOne": plate.replacingOccurrences(of: "O", with: "0")]
    for row in ["Two", "Three", "Four", "Five"] { fields["ctl00$MainContent$txtInputRow" + row] = "" }
    for token in ["__VIEWSTATE", "__VIEWSTATEGENERATOR", "__EVENTVALIDATION"] {
        fields[token] = try capture("<input[^>]*name=\"\(token)\"[^>]*value=\"([^\"]*)\"", in: first)
    }
    var safe = CharacterSet.alphanumerics
    safe.insert(charactersIn: "-._")
    let body = fields.map { "\($0.key.addingPercentEncoding(withAllowedCharacters: safe)!)=\($0.value.addingPercentEncoding(withAllowedCharacters: safe)!)" }.joined(separator: "&")
    var post = URLRequest(url: url)
    post.httpMethod = "POST"
    post.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
    post.setValue(url.absoluteString, forHTTPHeaderField: "Referer")
    post.httpBody = Data(body.utf8)
    let verdict = try capture("id=\"MainContent_lblOutputRowOne\"[^>]*>(.*?)</span>", in: try await page(post))
        .trimmingCharacters(in: .whitespacesAndNewlines)
    switch verdict {
    case "AVAILABLE": return true
    case "NOT AVAILABLE": return false
    default: throw URLError(.cannotParseResponse) // never guess
    }
}
