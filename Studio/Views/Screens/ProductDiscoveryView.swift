import SwiftUI

struct ProductDiscoveryView: View {
    @State private var viewModel = ProductListViewModel()
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerSection
                searchSection
                categorySection
                contentSection
            }
            .screenBackground()
            .dismissKeyboardOnTap(isFocused: $isSearchFocused)
            #if os(iOS)
            .navigationBarHidden(true)
            #endif
            .task {
                await viewModel.loadProducts()
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: AppConstants.Spacing.xSmall) {
                Text("Discover")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(AppColor.primaryText)

                Text("Find your perfect home goods")
                    .font(.subheadline)
                    .foregroundStyle(AppColor.secondaryText)
            }

            Spacer()

            sortMenu
        }
        .padding(.horizontal, AppConstants.Padding.horizontal)
        .padding(.top, AppConstants.Padding.medium)
        .padding(.bottom, AppConstants.Spacing.small)
    }

    private var sortMenu: some View {
        Menu {
            ForEach(SortOption.allCases) { option in
                Button {
                    viewModel.selectSortOption(option)
                } label: {
                    HStack {
                        Text(option.rawValue)
                        if viewModel.sortOption == option {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack(spacing: AppConstants.Spacing.xSmall) {
                Image(systemName: "arrow.up.arrow.down")
                Text("Sort")
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(AppColor.accentBlue)
            .padding(.horizontal, AppConstants.Padding.medium)
            .padding(.vertical, AppConstants.Padding.small)
            .background(AppColor.chipBackground)
            .clipShape(Capsule())
        }
        .accessibilityLabel("Sort products")
    }

    // MARK: - Search & Categories

    private var searchSection: some View {
        SearchBarView(text: viewModel.searchTextBinding, isFocused: $isSearchFocused)
            .padding(.horizontal, AppConstants.Padding.horizontal)
            .padding(.bottom, AppConstants.Spacing.medium)
    }

    private var categorySection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppConstants.Spacing.small) {
                ForEach(Category.filterOptions, id: \.self) { category in
                    CategoryChipView(
                        title: Category.displayName(for: category),
                        isSelected: viewModel.selectedCategory == category
                    ) {
                        viewModel.selectCategory(category)
                    }
                }
            }
            .padding(.horizontal, AppConstants.Padding.horizontal)
        }
        .padding(.bottom, AppConstants.Spacing.medium)
    }

    // MARK: - Content

    @ViewBuilder
    private var contentSection: some View {
        switch viewModel.viewState {
        case .loading:
            LoadingView()
        case .loaded:
            productList
        case .empty:
            EmptyStateView()
        case .error(let message):
            ErrorStateView(message: message) {
                Task { await viewModel.retry() }
            }
        }
    }

    private var productList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: AppConstants.Spacing.large) {
                    Color.clear
                        .frame(height: 0)
                        .id(ProductListAnchor.top)

                    ForEach(viewModel.displayedProducts) { product in
                        ProductCardCell(product: product)
                    }
                }
                .padding(.horizontal, AppConstants.Padding.horizontal)
                .padding(.bottom, AppConstants.Padding.large)
            }
            #if os(iOS)
            .scrollDismissesKeyboard(.interactively)
            #endif
            .onChange(of: viewModel.selectedCategory) { _, _ in
                scrollToTop(using: proxy)
            }
        }
    }

    private func scrollToTop(using proxy: ScrollViewProxy) {
        withAnimation(.easeOut(duration: AppConstants.Animation.duration)) {
            proxy.scrollTo(ProductListAnchor.top, anchor: .top)
        }
    }
}

// MARK: - Scroll Anchor

private enum ProductListAnchor {
    static let top = "product-list-top"
}

#Preview {
    ProductDiscoveryView()
}
