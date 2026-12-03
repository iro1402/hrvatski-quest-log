# Hrvatski Quest Log

Hrvatski prijevodi zadataka i dostupnih NPC razgovora za **WoW Forever**.

Trenutna verzija: **0.1.272** · Interface: **16001** · 5.914 quest ID-ova u bazi prijevoda.

## Preuzimanje i instalacija

1. [Preuzmi Hrvatski Quest Log 0.1.272](https://github.com/iro1402/hrvatski-quest-log/raw/refs/heads/main/release/WoW-Forever/0.1.272/Hrvatski-Quest-Log-0.1.272.zip).
2. Raspakiraj mapu `QuestHrvatski` u `World of Warcraft/_forever_/Interface/AddOns/`.
3. Ako je addon već instaliran, zamijeni njegove datoteke. Sačuvaj postojeće SavedVariables.
4. U igri upiši `/reload` i ponovno otvori zadatak.

Unutar instalacijske mape mora biti `QuestHrvatski/QuestHrvatski.toc`.

## Korištenje

- Gumb **HR/EN** kod NPC-a i u gornjoj traci detalja zadatka uz kartu prebacuje jezik prikaza.
- `/qhr hr` i `/qhr en` uključuju hrvatski odnosno engleski prikaz.
- `/qhr show 95472` otvara dodatni pregled svih dostupnih dijelova zadatka, s vlastitim prebacivanjem HR/EN.
- Nepoznat ili promijenjen izvorni tekst ostaje na engleskom.

Addon prevodi prikaz i čuva izvorne engleske WoW API rezultate. Interna mapa i SavedVariables zadržavaju naziv `QuestHrvatski`. Podržan je rad uz Zygor; prijevodi ne mijenjaju njegove podatke.

## U ovoj verziji

Dodani su cijeli tekstovi napretka i završetka zadatka **Utješna nagrada** kod Friz Frazzlespark, uključujući gestu s košuljom. Uključeni su prethodni ispravci iz Uldamana i Ironforgea te HR/EN gumb uz kartu.

Provjereni su Lua 5.1 učitavanje, prijevodi, povratak na engleski prikaz, zaštita od zamjene drukčijeg izvornog teksta i dodatni prozor za pregled. Položaj novog gumba uz kartu još nije potvrđen u živoj igri.

## Sadržaj repozitorija

Instalacijske datoteke i ZIP nalaze se u `release/WoW-Forever/0.1.272/`. Distribucija sadrži pet Lua datoteka, TOC i dokumentaciju. Razvojni izvozi, alati, testovi i osobni SavedVariables nisu uključeni.

Detaljnije upute i bilješke nalaze se u [dokumentaciji addona](release/WoW-Forever/0.1.272/QuestHrvatski/README.md). Kontrolne sume instalacijskih datoteka nalaze se u [manifestu](release/WoW-Forever/0.1.272-manifest.json).
