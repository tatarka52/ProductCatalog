import Foundation

struct ProductApiClient {
    func loadProducts() async throws -> [PriceRecord] {
        guard let url = URL(
            string: "https://prices.openfoodfacts.org/api/v1/prices?currency=RUB&size=100&order_by=-date"
        ) else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(ProductResponse.self, from: data).items
    }
}
