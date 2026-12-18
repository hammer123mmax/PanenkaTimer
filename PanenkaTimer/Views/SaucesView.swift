import SwiftUI

struct SaucesView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                AppBackdrop()
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        BrandMark().padding(.top, 12)
                        VStack(alignment: .leading, spacing: 7) {
                            Eyebrow(text: "Omáčky")
                            Text("Dobrá pánev.\nJeště lepší tečka.")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .tracking(-0.7)
                                .foregroundStyle(Palette.cream)
                            Text("Šest receptů, které využijí výpečky po mase.")
                                .font(.system(size: 14))
                                .foregroundStyle(Palette.muted)
                        }

                        ForEach(SauceRecipe.all) { recipe in
                            NavigationLink {
                                SauceRecipeDetailView(recipe: recipe)
                            } label: {
                                SauceRecipeCard(recipe: recipe)
                            }
                            .buttonStyle(WarmButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct SauceRecipeCard: View {
    let recipe: SauceRecipe

    var body: some View {
        SurfaceCard(cornerRadius: 23) {
            HStack(spacing: 15) {
                ZStack {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .fill(LinearGradient(colors: [Palette.ember.opacity(0.25), Palette.vermilion.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    Image(systemName: recipe.symbol)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundStyle(Palette.ember)
                }
                .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 5) {
                    Text(recipe.title)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(Palette.cream)
                    Text(recipe.subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                        .lineLimit(2)
                    Label("\(recipe.minutes) min", systemImage: "clock")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(Palette.ember)
                        .padding(.top, 2)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Palette.muted.opacity(0.7))
            }
        }
    }
}

private struct SauceRecipeDetailView: View {
    let recipe: SauceRecipe
    @State private var checkedIngredients: Set<Int> = []

    private var storageKey: String { "panenka.recipe.checklist.\(recipe.id)" }

    var body: some View {
        ZStack {
            AppBackdrop()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    SurfaceCard(cornerRadius: 26) {
                        VStack(alignment: .leading, spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 18, style: .continuous)
                                    .fill(LinearGradient(colors: [Palette.ember.opacity(0.28), Palette.vermilion.opacity(0.1)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                Image(systemName: recipe.symbol)
                                    .font(.system(size: 28, weight: .medium))
                                    .foregroundStyle(Palette.ember)
                            }
                            .frame(width: 64, height: 64)
                            Eyebrow(text: "Recept pro Maxe · \(recipe.minutes) minut")
                            Text(recipe.title)
                                .font(.system(size: 30, weight: .bold, design: .rounded))
                                .foregroundStyle(Palette.cream)
                            Text(recipe.subtitle)
                                .font(.system(size: 14))
                                .foregroundStyle(Palette.muted)
                        }
                    }

                    SurfaceCard {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("Suroviny")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                    .foregroundStyle(Palette.cream)
                                Spacer()
                                Text("\(checkedIngredients.count)/\(recipe.ingredients.count)")
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                    .foregroundStyle(Palette.ember)
                            }
                            ForEach(recipe.ingredients) { ingredient in
                                Button {
                                    if checkedIngredients.contains(ingredient.id) {
                                        checkedIngredients.remove(ingredient.id)
                                    } else {
                                        checkedIngredients.insert(ingredient.id)
                                    }
                                } label: {
                                    HStack(spacing: 11) {
                                        Image(systemName: checkedIngredients.contains(ingredient.id) ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 19, weight: .regular))
                                            .foregroundStyle(checkedIngredients.contains(ingredient.id) ? Palette.sage : Palette.muted)
                                        Text(ingredient.amount)
                                            .font(.system(size: 13, weight: .bold, design: .rounded))
                                            .foregroundStyle(Palette.cream)
                                            .frame(minWidth: 68, alignment: .leading)
                                        Text(ingredient.name)
                                            .font(.system(size: 13))
                                            .foregroundStyle(checkedIngredients.contains(ingredient.id) ? Palette.muted : Palette.cream.opacity(0.88))
                                            .strikethrough(checkedIngredients.contains(ingredient.id), color: Palette.muted)
                                            .multilineTextAlignment(.leading)
                                        Spacer(minLength: 0)
                                    }
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(ingredient.amount) \(ingredient.name)")
                                .accessibilityValue(checkedIngredients.contains(ingredient.id) ? "Označeno" : "Neoznačeno")
                                .accessibilityAddTraits(.isButton)
                            }
                        }
                    }

                    SurfaceCard {
                        VStack(alignment: .leading, spacing: 17) {
                            Text("Postup")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(Palette.cream)
                            ForEach(Array(recipe.instructions.enumerated()), id: \.offset) { index, instruction in
                                HStack(alignment: .top, spacing: 13) {
                                    Text("\(index + 1)")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundStyle(Palette.ember)
                                        .frame(width: 28, height: 28)
                                        .background(Palette.ember.opacity(0.12), in: Circle())
                                    Text(instruction)
                                        .font(.system(size: 14))
                                        .foregroundStyle(Palette.cream.opacity(0.92))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }

                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "fork.knife.circle.fill")
                            .foregroundStyle(Palette.sage)
                        Text(recipe.servingNote)
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 4)
                }
                .padding(20)
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(recipe.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbarBackground(Palette.ink.opacity(0.96), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            checkedIngredients = Set(UserDefaults.standard.array(forKey: storageKey) as? [Int] ?? [])
        }
        .onChange(of: checkedIngredients) { value in
            UserDefaults.standard.set(Array(value).sorted(), forKey: storageKey)
        }
    }
}
