import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var store: CookingTimerStore

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackdrop()
                ScrollView {
                    VStack(alignment: .leading, spacing: 19) {
                        BrandMark().padding(.top, 12)
                        VStack(alignment: .leading, spacing: 7) {
                            Eyebrow(text: "Maxův zápisník")
                            Text("Už se povedlo.")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .tracking(-0.7)
                                .foregroundStyle(Palette.cream)
                            Text("Posledních 20 vaření zůstává uložených přímo v telefonu.")
                                .font(.system(size: 14))
                                .foregroundStyle(Palette.muted)
                        }

                        if store.history.isEmpty {
                            emptyState
                        } else {
                            HStack {
                                Text("POSLEDNÍ VAŘENÍ")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .tracking(1.6)
                                    .foregroundStyle(Palette.ember)
                                Spacer()
                                Text("\(store.history.count) záznamů")
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Palette.muted)
                            }
                            .padding(.top, 4)

                            ForEach(store.history) { record in
                                recordCard(record)
                            }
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

    private var emptyState: some View {
        SurfaceCard(cornerRadius: 27) {
            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Palette.ember)
                    .frame(width: 58, height: 58)
                    .background(Palette.ember.opacity(0.12), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                Text("První zápis čeká na tebe.")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(Palette.cream)
                Text("Po dokončení časovače se sem uloží váha, propečení a čas každého vaření.")
                    .font(.system(size: 14))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 6)
    }

    private func recordCard(_ record: CookRecord) -> some View {
        SurfaceCard(cornerRadius: 22) {
            VStack(alignment: .leading, spacing: 13) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(record.finishedAt.formatted(.dateTime.locale(Locale(identifier: "cs_CZ")).day().month(.wide).year()))
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(Palette.cream)
                        Text(record.finishedAt.formatted(.dateTime.locale(Locale(identifier: "cs_CZ")).hour().minute()))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 19))
                        .foregroundStyle(Palette.sage)
                }
                Rectangle().fill(Palette.line).frame(height: 1)
                HStack(spacing: 8) {
                    recordTag("\(record.weightGrams) g", icon: "scalemass")
                    recordTag(record.doneness.title, icon: "thermometer.medium")
                    recordTag("Plán · \(record.plannedSeconds.minutesString)", icon: "clock")
                }
            }
        }
    }

    private func recordTag(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(Palette.cream.opacity(0.85))
            .padding(.horizontal, 9)
            .padding(.vertical, 8)
            .background(Palette.ink.opacity(0.7), in: Capsule())
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }
}
