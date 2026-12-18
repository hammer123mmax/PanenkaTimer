import Foundation

struct RecipeIngredient: Identifiable, Hashable {
    let id: Int
    let amount: String
    let name: String
}

struct SauceRecipe: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let minutes: Int
    let symbol: String
    let ingredients: [RecipeIngredient]
    let instructions: [String]
    let servingNote: String

    static let all: [SauceRecipe] = [
        SauceRecipe(
            id: "pepper",
            title: "Pepřová klasika",
            subtitle: "Krémová, výrazná a hotová na stejné pánvi.",
            minutes: 15,
            symbol: "sparkles",
            ingredients: [
                .init(id: 0, amount: "1", name: "menší šalotka, najemno"),
                .init(id: 1, amount: "1 lžička", name: "zelený pepř v nálevu"),
                .init(id: 2, amount: "100 ml", name: "hovězího nebo kuřecího vývaru"),
                .init(id: 3, amount: "120 ml", name: "smetany ke šlehání"),
                .init(id: 4, amount: "1 lžička", name: "dijonské hořčice"),
                .init(id: 5, amount: "20 g", name: "studeného másla")
            ],
            instructions: [
                "Po vyjmutí masa slij přebytečný tuk a nech v pánvi výpečky.",
                "Přidej šalotku a pepř. Zvolna míchej asi 2 minuty, až šalotka změkne.",
                "Přilij vývar, ode dna uvolni přípečky a zredukuj zhruba na polovinu.",
                "Vmíchej smetanu s hořčicí a nech 3–4 minuty lehce probublávat.",
                "Stáhni z ohně a zašlehej studené máslo. Ochutnej a případně dosol."
            ],
            servingNote: "Přelij přes plátky nebo podávej zvlášť, aby zůstala kůrka křupavá."
        ),
        SauceRecipe(
            id: "mushroom",
            title: "Lesní žampiony",
            subtitle: "Zlaté houby, tymián a sametová smetana.",
            minutes: 18,
            symbol: "leaf",
            ingredients: [
                .init(id: 0, amount: "250 g", name: "žampionů, na plátky"),
                .init(id: 1, amount: "1", name: "šalotka, najemno"),
                .init(id: 2, amount: "1 lžíce", name: "olivového oleje"),
                .init(id: 3, amount: "1 snítka", name: "čerstvého tymiánu"),
                .init(id: 4, amount: "100 ml", name: "vývaru"),
                .init(id: 5, amount: "120 ml", name: "smetany ke šlehání"),
                .init(id: 6, amount: "1 lžička", name: "hladké mouky (volitelně)")
            ],
            instructions: [
                "V pánvi rozehřej olej a žampiony opékej v jedné vrstvě, dokud nezezlátnou.",
                "Přidej šalotku a lístky tymiánu. Restuj další 2 minuty.",
                "Zapraš moukou, pokud chceš hustší omáčku, a krátce promíchej.",
                "Přilij vývar a seškrábni výpečky. Vař 3 minuty.",
                "Vmíchej smetanu a nech zvolna zhoustnout. Dochuť solí a čerstvě mletým pepřem."
            ],
            servingNote: "Funguje skvěle s bramborovou kaší, noky nebo opečenou bagetou."
        ),
        SauceRecipe(
            id: "mustard-honey",
            title: "Med a dijon",
            subtitle: "Sladkokyselá rovnováha s jemným řízem.",
            minutes: 12,
            symbol: "drop.fill",
            ingredients: [
                .init(id: 0, amount: "1", name: "stroužek česneku, najemno"),
                .init(id: 1, amount: "100 ml", name: "jablečného džusu nebo vývaru"),
                .init(id: 2, amount: "100 ml", name: "smetany"),
                .init(id: 3, amount: "1 lžíce", name: "dijonské hořčice"),
                .init(id: 4, amount: "2 lžičky", name: "medu"),
                .init(id: 5, amount: "1 lžička", name: "jablečného octa"),
                .init(id: 6, amount: "15 g", name: "másla")
            ],
            instructions: [
                "Do pánve po mase dej máslo a česnek. Restuj jen 30 sekund, aby nezhořkl.",
                "Přilij džus nebo vývar a vařečkou uvolni výpečky.",
                "Přidej smetanu, hořčici a med. Míchej na mírném ohni 4–5 minut.",
                "Zakápni octem, ochutnej a dolaď solí, pepřem nebo kapkou medu.",
                "Nech minutu odstát; omáčka se ještě lehce spojí."
            ],
            servingNote: "Výborná k pečené mrkvi a křupavým bramborám."
        ),
        SauceRecipe(
            id: "red-wine",
            title: "Červené víno",
            subtitle: "Šalotka, tymián a lesklá máslová tečka.",
            minutes: 20,
            symbol: "wineglass.fill",
            ingredients: [
                .init(id: 0, amount: "2", name: "šalotky, na tenké plátky"),
                .init(id: 1, amount: "150 ml", name: "suchého červeného vína"),
                .init(id: 2, amount: "150 ml", name: "hovězího vývaru"),
                .init(id: 3, amount: "1 snítka", name: "tymiánu"),
                .init(id: 4, amount: "1 lžička", name: "balzamikového octa"),
                .init(id: 5, amount: "25 g", name: "studeného másla")
            ],
            instructions: [
                "Na výpečcích pomalu změkči šalotku, přibližně 4 minuty.",
                "Přilij víno a přidej tymián. Zvolna redukuj, až zůstane asi polovina.",
                "Přidej vývar a balzamikový ocet. Vař dalších 5–7 minut.",
                "Vyjmi tymián a případně omáčku přeceď přes jemné sítko.",
                "Odstav a po kouscích zašlehej studené máslo. Dochuť solí."
            ],
            servingNote: "Použij víno, které by sis nalil do skleničky; kvalita je v chuti znát."
        ),
        SauceRecipe(
            id: "herb-butter",
            title: "Bylinkové máslo",
            subtitle: "Rychlá voňavá emulze s česnekem a citronem.",
            minutes: 8,
            symbol: "sun.max.fill",
            ingredients: [
                .init(id: 0, amount: "60 g", name: "másla"),
                .init(id: 1, amount: "1", name: "malý stroužek česneku, najemno"),
                .init(id: 2, amount: "1 lžíce", name: "nasekané petrželky"),
                .init(id: 3, amount: "1 lžička", name: "nasekané pažitky"),
                .init(id: 4, amount: "½", name: "citronu (kůra a pár kapek šťávy)"),
                .init(id: 5, amount: "2 lžíce", name: "vývaru nebo vody")
            ],
            instructions: [
                "V malé misce promíchej změklé máslo, petrželku, pažitku a citronovou kůru.",
                "V pánvi krátce zahřej česnek s vývarem, jen aby se rozvoněl.",
                "Stáhni plamen a po malých kouscích zašlehej bylinkové máslo.",
                "Přidej pár kapek citronové šťávy, osol a opepři.",
                "Omáčku už nevař; hned ji přelij přes nakrájené maso."
            ],
            servingNote: "Lehká volba k zeleným fazolkám, chřestu nebo pečené zelenině."
        ),
        SauceRecipe(
            id: "cider",
            title: "Jablečný cider",
            subtitle: "Ovocná pánev s hořčicí a trochou smetany.",
            minutes: 16,
            symbol: "leaf.circle.fill",
            ingredients: [
                .init(id: 0, amount: "1", name: "menší jablko, nahrubo nastrouhané"),
                .init(id: 1, amount: "120 ml", name: "suchého jablečného cideru"),
                .init(id: 2, amount: "100 ml", name: "vývaru"),
                .init(id: 3, amount: "1 lžička", name: "dijonské hořčice"),
                .init(id: 4, amount: "80 ml", name: "smetany"),
                .init(id: 5, amount: "15 g", name: "studeného másla"),
                .init(id: 6, amount: "1 špetka", name: "čerstvého tymiánu")
            ],
            instructions: [
                "Na pánvi po mase změkči nastrouhané jablko a tymián asi 3 minuty.",
                "Přilij cider a zredukuj ho zhruba na polovinu.",
                "Přidej vývar a hořčici, promíchej a vař další 3 minuty.",
                "Vmíchej smetanu a zvolna prohřívej do požadované hustoty.",
                "Odstav, zašlehej máslo a dochuť solí a pepřem."
            ],
            servingNote: "Jemná jablečná chuť si rozumí se zelím, kaštany i pečenou dýní."
        )
    ]
}
