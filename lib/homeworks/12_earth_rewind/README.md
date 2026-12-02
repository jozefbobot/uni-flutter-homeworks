# Earth Rewind

Záverečný projekt porovnáva satelitné snímky toho istého miesta z dvoch dátumov. Ponúka Nitru, Bratislavu, Vysoké Tatry a Benátky.

## Spustenie

Príkaz spusti z koreňa repozitára so zapnutým simulátorom alebo pripojeným zariadením.

```bash
flutter run -t lib/homeworks/12_earth_rewind/main.dart
```

1. Vyber lokalitu a obdobie a stlač **Vyhľadať snímky**.
2. Označ dva dostupné dátumy a otvor **Porovnať snímky**.
3. Stlač **Uložiť porovnanie**. Po opätovnom spustení ho otvoríš z úvodnej obrazovky.

## Splnenie zadania

| Požiadavka | Implementácia |
| --- | --- |
| Tri obrazovky a navigácia | `LocationScreen`, `ImagesScreen`, `ComparisonScreen` s `Navigator.push()` a `Navigator.pop()` |
| Vstup používateľa | Výber lokality, obdobia a dvoch rôznych dátumov |
| Správa stavu | `SatelliteProvider` cez `ChangeNotifierProvider` |
| Dátové modely | `SatelliteLocation`, `SatelliteImage` a `ImageComparison` |
| Odovzdávanie dát | Lokalita, obdobie a vybraný pár snímok sa odovzdávajú konštruktorom obrazoviek |
| Responzívne rozloženie | `ListView` pre zoznam, `Column` pre úzky displej a `Row` s `Expanded` pre široký displej |
| Externé API | Balík `http` načíta JSON z katalógu STAC a oba obrazové výrezy |
| Bonus | Lokalita, dátumy a identifikátory snímok sa ukladajú do súboru `earth_rewind_comparisons.json` v aplikačnom úložisku. Načítajú sa aj porovnania uložené pred premenovaním. |

Obrázky sa načítavajú cez internet z verejnej služby Microsoft Planetary Computer. Oba výrezy používajú rovnaké súradnice a rozmery. Uvedená oblačnosť patrí celej satelitnej scéne.

[Katalóg Sentinel‑2 L2A](https://planetarycomputer.microsoft.com/api/stac/v1/collections/sentinel-2-l2a) · [Data API](https://planetarycomputer.microsoft.com/api/data/v1/docs) · [Licencia Copernicus Sentinel](https://ewds.climate.copernicus.eu/licences/ec-sentinel)
