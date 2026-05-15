import Foundation

struct CarImageService {

    // Fetches the Wikipedia thumbnail for a given car brand + model.
    // Falls back to the brand-only page if the model page has no image.
    static func fetchImageURL(brand: String, model: String) async -> URL? {
        if let url = await fetchWikipediaThumbnail(for: "\(brand) \(model)") {
            return url
        }
        return await fetchWikipediaThumbnail(for: "\(brand) \(model) (automobile)")
    }

    private static func fetchWikipediaThumbnail(for title: String) async -> URL? {
        let encoded = title
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: " ", with: "_")

        guard let url = URL(string: "https://en.wikipedia.org/api/rest_v1/page/summary/\(encoded)") else {
            return nil
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
            let decoded = try JSONDecoder().decode(WikipediaSummary.self, from: data)
            return decoded.thumbnail.flatMap { URL(string: $0.source) }
        } catch {
            return nil
        }
    }
}

private struct WikipediaSummary: Decodable {
    let thumbnail: Thumbnail?

    struct Thumbnail: Decodable {
        let source: String
    }
}
