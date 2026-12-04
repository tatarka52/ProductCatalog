import Foundation

struct ProductRepository {
    private let client = ProductApiClient()

    func loadProducts() async throws -> [Product] {
        let records = try await client.loadProducts()
        var products: [Product] = []
        var codes: Set<String> = []

        for record in records {
            guard let food = record.product,
                  let title = food.product_name,
                  title.range(of: "[А-Яа-яЁё]", options: .regularExpression) != nil,
                  let image = food.image_url, !image.isEmpty,
                  let tags = food.categories_tags, !tags.isEmpty,
                  record.currency == "RUB" else { continue }

            guard codes.insert(food.code).inserted else { continue }

            var details = ["Штрихкод: " + food.code]
            if let brand = food.brands, !brand.isEmpty {
                details.append("Бренд: " + cleanText(brand))
            }
            if let quantity = food.quantity, !quantity.isEmpty {
                details.append("Количество: " + cleanText(quantity))
            }

            products.append(Product(
                id: food.id,
                title: cleanText(title),
                description: details.joined(separator: "\n"),
                category: categoryTitle(tags),
                price: record.price,
                thumbnail: image,
                date: record.date
            ))
        }

        return products
    }

    private func cleanText(_ text: String) -> String {
        text.replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&#39;", with: "'")
    }

    private func categoryTitle(_ tags: [String]) -> String {
        if tags.contains("en:dairies") { return "Молочные продукты" }
        if tags.contains("en:meats") { return "Мясо" }
        if tags.contains("en:seafood") { return "Рыба и морепродукты" }
        if tags.contains("en:beverages") { return "Напитки" }
        if tags.contains("en:sweet-snacks") { return "Сладости" }
        if tags.contains("en:breads") { return "Хлеб" }
        if tags.contains("en:pastas") { return "Макароны" }
        if tags.contains("en:cereals-and-potatoes") { return "Крупы и картофель" }
        if tags.contains("en:fruits-and-vegetables") { return "Овощи и фрукты" }
        return "Другие продукты"
    }
}
