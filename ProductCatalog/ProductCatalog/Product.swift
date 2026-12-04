import Foundation

struct Product: Identifiable {
    let id: Int
    let title: String
    let description: String
    let category: String
    let price: Double
    let thumbnail: String
    let date: String

    var priceDate: String {
        date.split(separator: "-").reversed().joined(separator: ".")
    }
}

struct ProductResponse: Decodable {
    let items: [PriceRecord]
}

struct PriceRecord: Decodable {
    let product: FoodProduct?
    let price: Double
    let currency: String
    let date: String
}

struct FoodProduct: Decodable {
    let id: Int
    let code: String
    let product_name: String?
    let image_url: String?
    let categories_tags: [String]?
    let brands: String?
    let quantity: String?
}
