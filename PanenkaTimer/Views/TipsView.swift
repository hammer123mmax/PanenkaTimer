import SwiftUI

private struct KitchenTip: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
}

struct TipsView: View {
    private let tips: [KitchenTip] = [
        .init(id: "salt", title: "Osol včas", detail: "Na 600 g masa počítej přibližně 6 g soli a čerstvě mletý pepř. Osol 20–30 minut předem, nebo těsně před pánví. Pokud povrch zvlhl, osuší ho ještě jednou.", symbol: "sparkle"),
        .init(id: "prep", title: "Očisti, ale nemyj", detail: "Maso osuš papírovou utěrkou a ostrým nožem odřízni stříbrnou blánu i volný tuk. Syrovou panenku pod vodou nemyj — kapky mohou roznést bakterie po kuchyni. Tenký ocásek můžeš zahnout pod maso a přichytit provázkem.", symbol: "hands.sparkles"),
        .init(id: "pan", title: "Pánev pořádně rozehřej", detail: "Použij těžší pánev a 1–2 lžíce oleje s vyšším bodem zakouření. Olej má být lesklý a snadno se rozlévat, ale nemá výrazně kouřit. Maso se při vložení musí ozvat; nepřeplň pánev.", symbol: "flame"),
        .init(id: "butter", title: "Máslové dokončení", detail: "Po opečení stran stáhni výkon na středně nízký. Přidej 25–30 g másla, 2–3 rozmáčknuté stroužky česneku a tymián nebo rozmarýn. Nakloň pánev a přelévej maso lžící; každou minutu ho otoč. Máslo nesmí zčernat. Dopeč obvykle ještě 4–8 minut podle tloušťky a teploměru; když střed nedosáhl cíle, přidávej minutu a pokračuj.", symbol: "drop.fill"),
        .init(id: "rest", title: "Nech šťávu vrátit", detail: "Po dosažení cílové teploty přesuň maso na prkénko nebo teplý talíř a volně přikryj alobalem na 8 minut. Teplota ještě může mírně stoupnout; alobal neutahuj, aby kůrka nezvlhla.", symbol: "pause.circle"),
        .init(id: "slice", title: "Krájej přes vlákno", detail: "Najdi směr svalových vláken a řež kolmo na ně. Plátky široké 1,5–2 cm se lépe koušou a hezky drží šťávu. Na závěr je můžeš přelít trochou másla z pánve.", symbol: "scissors"),
        .init(id: "choose", title: "Vyber dobrý kus", detail: "Hledej pevnou, rovnoměrně růžovou panenku bez šedých míst a přebytečné tekutiny v obalu. Podobná tloušťka po celé délce znamená rovnoměrnější propečení.", symbol: "checkmark.seal"),
        .init(id: "sides", title: "Přílohy bez stresu", detail: "Zatímco maso odpočívá, dodělej kaši, pečené brambory nebo zelené fazolky. K panence sedí i jablečné chutě, šalvěj, hořčice a jemné červené víno.", symbol: "carrot")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackdrop()
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        BrandMark().padding(.top, 12)
                        VStack(alignment: .leading, spacing: 7) {
                            Eyebrow(text: "Malé věci, velký rozdíl")
                            Text("Kuchyňské\njistoty.")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .tracking(-0.7)
                                .foregroundStyle(Palette.cream)
                            Text("Pár klidných návyků, které zlepší každý kus.")
                                .font(.system(size: 14))
                                .foregroundStyle(Palette.muted)
                        }

                        temperatureCard

                        ForEach(tips) { tip in
                            tipCard(tip)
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

    private var temperatureCard: some View {
        SurfaceCard(cornerRadius: 25) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    Image(systemName: "thermometer.medium")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Palette.sage)
                    VStack(alignment: .leading, spacing: 3) {
                        Eyebrow(text: "Teplota v jádře")
                        Text("Teploměr má poslední slovo")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundStyle(Palette.cream)
                    }
                }

                HStack(spacing: 8) {
                    temperaturePill(title: "Růžová", value: "63–65 °C")
                    temperaturePill(title: "Střední", value: "66–68 °C")
                    temperaturePill(title: "Propečená", value: "71–74 °C")
                }

                Text("Časy v aplikaci jsou odhad podle váhy a propečení. Změř nejtlustší místo čistou vpichovou sondou. USDA pro celý kus vepřového uvádí nejméně 63 °C a alespoň 3 minuty odpočinku; britská FSA doporučuje standard 70 °C po 2 minuty. Drž se pravidel platných tam, kde vaříš. Po sundání může teplota ještě mírně stoupnout.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func temperaturePill(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(Palette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(Palette.cream)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Palette.ink.opacity(0.6), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private func tipCard(_ tip: KitchenTip) -> some View {
        SurfaceCard(cornerRadius: 22) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: tip.symbol)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Palette.ember)
                    .frame(width: 38, height: 38)
                    .background(Palette.ember.opacity(0.1), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                VStack(alignment: .leading, spacing: 6) {
                    Text(tip.title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(Palette.cream)
                    Text(tip.detail)
                        .font(.system(size: 13))
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
