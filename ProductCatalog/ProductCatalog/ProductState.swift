import Foundation
import Combine

enum ProductSort: CaseIterable {
    case none
    case cheapest
    case mostExpensive

    var title: String {
        switch self {
        case .none: return "Без сортировки"
        case .cheapest: return "Сначала дешёвые"
        case .mostExpensive: return "Сначала дорогие"
        }
    }
}

@MainActor
class ProductState: ObservableObject {
    @Published var products: [Product] = []
    @Published var isLoading = false
    @Published var errorText: String?

    @Published var searchText = ""
    @Published var selectedCategory = "Все"
    @Published var selectedSort = ProductSort.none

    @Published var onlyFavorites = false
    @Published private(set) var favoriteIDs: Set<Int>

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        favoriteIDs = Set(defaults.array(forKey: "favoriteOpenPricesProductIDs") as? [Int] ?? [])
    }

    func isFav(_ product: Product) -> Bool {
        favoriteIDs.contains(product.id)
    }

    func toggleFav(_ product: Product) {
        if isFav(product) {
            favoriteIDs.remove(product.id)
        } else {
            favoriteIDs.insert(product.id)
        }
        defaults.set(Array(favoriteIDs), forKey: "favoriteOpenPricesProductIDs")
    }

    var categories: [String] {
        ["Все"] + Set(products.map { $0.category }).sorted()
    }

    var shownProducts: [Product] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let result = products.filter { product in
            let matchesCategory = selectedCategory == "Все" ||
                product.category == selectedCategory
            let matchesSearch = query.isEmpty ||
                product.title.localizedStandardContains(query)
            let matchesFavorite = !onlyFavorites || isFav(product)
            return matchesCategory && matchesSearch && matchesFavorite
        }

        switch selectedSort {
        case .cheapest:
            return result.sorted { $0.price < $1.price }
        case .mostExpensive:
            return result.sorted { $0.price > $1.price }
        case .none:
            return result
        }
    }

    private let repo = ProductRepository()

    func load() async {
        guard !isLoading else { return }

        isLoading = true
        errorText = nil

        defer {
            isLoading = false
        }

        do {
            products = try await repo.loadProducts()
        } catch {
            errorText = "Не удалось загрузить товары. Проверьте интернет и повторите запрос."
        }
    }
}
