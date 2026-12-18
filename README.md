# Panenka

Prémiový kuchyňský časovač pro celou vepřovou panenku připravovanou na pánvi. Aplikace je v češtině, běží na iOS 16+ a používá pouze nativní frameworky Apple.

## Co umí

- Plán vaření podle váhy 300–1 000 g a propečení, s přehledem všech pěti kroků.
- Odpočet podle absolutního času, který pokračuje při zamknutí telefonu a po návratu z pozadí.
- Pauza, pokračování, přidání minuty, přeskočení, návrat o krok a reset s potvrzením.
- Místní upozornění se zvukem při dalších krocích, haptika a volitelné české hlasové hlášení.
- Šest omáček s postupem a uloženým odškrtáváním surovin, kuchyňské tipy a lokální historie posledních 20 vaření.
- Tmavé rozhraní navržené pro použití jednou rukou a při vaření.

Data vaření i odškrtnuté suroviny zůstávají na zařízení. Časovač je odhad; pro kontrolu propečení použij vpichový teploměr.

## Build a testy

Požadavky pro lokální build jsou Xcode a XcodeGen:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project PanenkaTimer.xcodeproj -scheme PanenkaTimer -configuration Release -sdk iphoneos CODE_SIGNING_ALLOWED=NO build
```

Testy logiky časovače, obnovy, upozornění a historie:

```sh
xcodebuild test -project PanenkaTimer.xcodeproj -scheme PanenkaTimer -destination 'platform=iOS Simulator,name=iPhone 16' CODE_SIGNING_ALLOWED=NO
```

Ikona je součástí asset catalogu. Pro její regenerování je potřeba Python s Pillow; aplikace ani její build tuto vývojářskou pomůcku nepotřebují:

```sh
python scripts/generate_icon.py
python scripts/generate_icon.py --check
```

## Nepodepsané IPA

Ve větvi `main` otevři GitHub Actions a ručně spusť workflow **Build unsigned IPA**. Workflow vytvoří nepodepsané `PanenkaTimer.ipa` a uloží ho jako artefakt `PanenkaTimer-ipa`. Před instalací do iPhonu ho podepiš vlastním sideloaderem.
