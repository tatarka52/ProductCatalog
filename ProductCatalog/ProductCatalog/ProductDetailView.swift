import SwiftUI

struct ProductDetailView: View {
    let product: Product

    @ObservedObject var vm: ProductState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                productImage
                productInfo
            }
            .padding(16)
        }
        .background(Color.gray.opacity(0.08))
        .navigationTitle("О продукте")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    vm.toggleFav(product)
                } label: {
                    Image(systemName: vm.isFav(product) ? "heart.fill" : "heart")
                        .foregroundStyle(.red)
                }
                .accessibilityLabel(vm.isFav(product) ? "Убрать из избранного" : "Добавить в избранное")
            }
        }
    }

    private var productImage: some View {
        AsyncImage(url: URL(string: product.thumbnail)) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Image(systemName: "photo")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
        }
        .frame(height: 240)
        .frame(maxWidth: .infinity)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
    }

    private var productInfo: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(product.title)
                .font(.title2.bold())

            Text(product.category)
                .foregroundStyle(.secondary)

            Text(
                product.price,
                format: .currency(code: "RUB").locale(Locale(identifier: "ru_RU"))
            )
                .font(.title2.weight(.semibold))

            Text("Цена зафиксирована " + product.priceDate)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("Цена зафиксирована в магазине на указанную дату и может отличаться от текущей.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Divider()

            Text("Информация о продукте")
                .font(.headline)
            Text(product.description)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
    }
}
