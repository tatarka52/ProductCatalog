import SwiftUI

struct ProductListScreen: View {
    @StateObject private var vm = ProductState()

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                searchField
                    .padding(.horizontal, 16)

                categoryBar
                sortPicker

                Toggle("Только избранное", isOn: $vm.onlyFavorites)
                    .font(.subheadline)
                    .tint(.blue)
                    .padding(.horizontal, 16)

                productList
            }
            .padding(.top, 8)
            .background(Color.gray.opacity(0.08))
            .navigationTitle("Продукты")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                if vm.products.isEmpty {
                    await vm.load()
                }
            }
        }
    }

    private var categoryBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(vm.categories, id: \.self) { category in
                    Button {
                        vm.selectedCategory = category
                    } label: {
                        Text(category)
                            .font(.subheadline)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(vm.selectedCategory == category ? Color.blue : Color.white)
                            .foregroundStyle(vm.selectedCategory == category ? .white : .primary)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(vm.selectedCategory == category ? .isSelected : [])
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var sortPicker: some View {
        HStack {
            Text("Сортировка")
                .foregroundStyle(.secondary)
            Spacer()
            Picker("Сортировка", selection: $vm.selectedSort) {
                ForEach(ProductSort.allCases, id: \.self) { sort in
                    Text(sort.title).tag(sort)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
        }
        .font(.subheadline)
        .padding(.horizontal, 16)
    }

    private var productList: some View {
        ScrollView {
            if vm.isLoading {
                ProgressView("Загружаем продукты…")
                    .padding(.top, 32)
            } else if let error = vm.errorText {
                VStack(spacing: 12) {
                    Text(error)
                        .foregroundStyle(.red)
                    Button("Повторить") {
                        Task { await vm.load() }
                    }
                }
                .padding()
            } else if vm.shownProducts.isEmpty {
                Text(vm.onlyFavorites ? "Нет избранных продуктов по выбранным условиям. Добавьте продукты сердечком или измените фильтры." : "Продукты не найдены. Измените поиск или категорию.")
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                LazyVStack(spacing: 10) {
                    ForEach(vm.shownProducts) { product in
                        productRow(product)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func productRow(_ product: Product) -> some View {
        HStack(spacing: 0) {
            NavigationLink {
                ProductDetailView(product: product, vm: vm)
            } label: {
                ProductCardView(product: product)
            }
            .buttonStyle(.plain)

            Button {
                vm.toggleFav(product)
            } label: {
                Image(systemName: vm.isFav(product) ? "heart.fill" : "heart")
                    .foregroundStyle(.red)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(vm.isFav(product) ? "Убрать из избранного" : "Добавить в избранное")
            .padding(.trailing, 8)
        }
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Поиск по названию", text: $vm.searchText)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !vm.searchText.isEmpty {
                Button {
                    vm.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Очистить поиск")
            }
        }
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }
}
