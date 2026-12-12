JobConfigLocales["sky_mechanicjob:sl"] = {
    Nui = {
        workshopConfig = {
            advancedPricingPreview = {
                compact = "Honda / kompaktni avtomobil",
                sports = "Športni avtomobil",
                super = "Superšportnik",
            },
            configs = {
                sky_mechanicjob = {
                    subtitle = "Nastavi mehanične poklice, trgovine, vozila in lokacije delavnic.",
                    title = "Mehanični poklici",
                },
            },
            creatorSections = {
                mobileDyno = {
                    entryLabel = "Postavitev mobilne merilne mize",
                    entryPluralLabel = "Postavitve mobilnih merilnih miz",
                    label = "Postavitve mobilnih merilnih miz",
                },
                workshops = {
                    entryLabel = "Delavnica",
                    entryPluralLabel = "Delavnice",
                    label = "Delavnice",
                },
            },
            diagnosticsSettings = {
                enabledLabel = "Omogoči diagnostiko vozila",
                enabledDescription = "Temu poklicu dovoli odpiranje diagnostike vozil in popravilo delov prek nje.",
            },
            extensions = {
                diagnosticsSettings = {
                    label = "Diagnostika vozila",
                    description = "Nastavi dostop tega poklica do diagnostike vozil.",
                },
                partsDeliveryShop = "Trgovina z dostavo delov",
                tuningCostProfile = {
                    description = "Nastavi stroške zmogljivosti, videza, koles in posebnih možnosti tega poklica. Stroški podpirajo sezname zahtevanih predmetov in objekte večstopenjskih nadgradenj.",
                    label = "Cene predelav",
                },
            },
            features = {
                tuningFreeCamera = {
                    label = "Prosta kamera v meniju predelav",
                    description = "Omogoči skrivanje kazalca s preslednico za prosto premikanje kamere. Escape še vedno zapre meni.",
                },
                tuningCamera = {
                    description = "Samodejno usmeri kamero na izbrani del. Ko je izklopljeno, ohrani običajno igralno kamero.",
                    label = "Samodejna kamera predelav",
                },
                jgMileage = {
                    description = "Uporabi JG Vehicle Mileage, ko njegov vir deluje. Sicer uporabi kilometrino Sky. JG HUD se nastavlja ločeno.",
                    label = "Kilometrina JG",
                },
                jgHud = {
                    description = "Prikaži izbrano kilometrino v JG HUD. Deluje brez JG Vehicle Mileage; namesti vmesnik HUD po navodilih README.",
                    label = "JG HUD",
                },
                brakeOverheating = {
                    description = "Omogoči večstopenjsko segrevanje zavor, žareče kolute, iskre pri kritični temperaturi in kratkotrajno oslabitev zavor.",
                    label = "Pregrevanje zavor",
                },
                electronicTuning = {
                    description = "Omogoči trajne predelave ECU, osvetlitve in vozniških pomagal.",
                    label = "Elektronske predelave",
                },
                handlingEditor = {
                    description = "Omogoči skrbniški urejevalnik in njegova samodejna pravila za registrske oznake in modele vozil. Po izklopu znova ustvari zadevna vozila, da ponastaviš že uveljavljene vrednosti.",
                    label = "Urejevalnik voznih lastnosti",
                },
                kuv = {
                    description = "Omogoči tehnične preglede za mehanike in policijo. Izklop skrije povezana dejanja in ohrani obstoječe zapise.",
                    label = "Tehnični pregled vozila",
                },
                mobileDyno = {
                    description = "Omogoči postavljivi napredni mobilni dinamometer, fizično krmiljenje in zaslone rezultatov, krmilnik ventilatorjev ter aplikacijo na tablici.",
                    label = "Mobilna merilna miza",
                },
                selfServiceOrderNotifications = {
                    description = "Obvesti zaposlene v službi, ko je ustvarjen nalog za samopostrežno predelavo.",
                    label = "Obvestila o samopostrežnih naročilih",
                },
                stance = {
                    description = "Prikaži nastavitve drže v vseh menijih predelav in omogoči predmet kompleta za nastavitev drže.",
                    label = "Drža vozila",
                },
                stanceWheelSize = {
                    description = "Prikaži, shrani in uveljavi spremembe velikosti koles v nastavitvah drže.",
                    label = "Velikost koles pri nastavitvi drže",
                },
                stanceWheelWidth = {
                    description = "Prikaži, shrani in uveljavi spremembe širine koles v nastavitvah drže.",
                    label = "Širina koles pri nastavitvi drže",
                },
                subscriptions = {
                    description = "Omogoči naročniške terminale delavnic, upravljanje in popuste za stranke.",
                    label = "Naročnine delavnice",
                },
                vehicleMaintenanceNotifications = {
                    description = "Obvesti lastnike, ko njihovo vozilo doseže nastavljeni prag vzdrževanja.",
                    label = "Obvestila o vzdrževanju vozila",
                },
                vehicleRegistration = {
                    description = "Omogoči registracijo vozil za mehanike in policijo, neodvisno od tehničnih pregledov.",
                    label = "Registracija vozila",
                },
            },
            fields = {
                quantity = "Količina",
            },
            locationDescriptions = {
                vehicle_registry = "Točko postavi v pregledovalni prostor delavnice. Za tehnične preglede in registracijo morajo biti vozila znotraj nastavljene pregledovalne razdalje.",
            },
            locationTypes = {
                mobile_dyno_monitor = {
                    description = "Položaj zaslona rezultatov merilne mize.",
                    label = "Zaslon rezultatov merilne mize",
                },
                mobile_dyno_station = {
                    description = "Položaj mobilne merilne postaje.",
                    label = "Mobilna merilna postaja",
                },
                vehicle_registry = "Točka za pregled / registracijo vozila",
            },
            settingFieldDescriptions = {
                radialEnabled = "Odpri mehanično obračunavanje prek krožnega menija.",
                allowTuningInvoices = "Pošlji košarico predelav najbližji stranki. Vgradnja se odklene po celotnem plačilu.",
                customerRange = "Največja razdalja v metrih za izdajanje računov bližnjim strankam.",
                allowAnalytics = "Dovoli analitiko obračunavanja, razen če jo preglasi pravilo čina.",
                allowCustomPrices = "Mehanikom dovoli urejanje cen postavk računa pred izdajo.",
                allowEstimates = "Dovoli predračune, ki jih morajo stranke sprejeti pred plačilom.",
                depositToSociety = "Potrjena plačila nakaži podjetju izdajatelju in jih zabeleži v financah.",
                allowImmediatePayment = "Dovoli neposredno plačilo računov tega poklica.",
                allowManualItems = "Mehanikom dovoli ustvarjanje poljubnih postavk računa.",
                allowPartialPayments = "Dovoli predujme in več plačil za en račun.",
                analyticsPeriodDays = "Število dni, vključenih v analitiko obračunavanja.",
                defaultDueDays = "Število dni do zapadlosti računa.",
                depositPercent = "Zahtevani odstotek predujma po izdaji računa ali sprejemu predračuna.",
                enabled = "Temu poklicu dovoli uporabo mehaničnega obračunavanja.",
                estimateLifetimeHours = "Število ur do poteka neodgovorjenega predračuna.",
                gradeRules = "Omejitve računov in dejanja, na voljo posameznemu činu mehanikov.",
                maxDiscountPercent = "Največji dovoljeni popust na račun.",
                maximumInvoiceAmount = "Splošni najvišji skupni znesek pred omejitvami činov.",
                maximumManualItems = "Največje število poljubnih postavk na dokument.",
                maximumReminders = "Največje dovoljeno število opominov na račun.",
                minimumInvoiceAmount = "Najnižji skupni znesek predračunov in računov.",
                minimumPartialPayment = "Najmanjše delno plačilo, razen manjšega preostalega zneska ali predujma.",
                reminderFee = "Pristojbina, dodana ob vsakem veljavnem opominu.",
                reminderGraceDays = "Število dni zamude, preden je dovoljen prvi opomin.",
                taxPercent = "Davek, dodan po popustih.",
            },
            settingFields = {
                radialEnabled = "Dejanje računa v krožnem meniju",
                allowTuningInvoices = "Računi za stranke predelav",
                customerRange = "Razdalja do stranke",
                allowAnalytics = "Računovodska analitika",
                allowCancellation = "Preklic",
                allowCustomPrices = "Dovoli cene po meri",
                allowEstimates = "Dovoli predračune",
                depositToSociety = "Nakazuj prihodke podjetja",
                allowImmediatePayment = "Dovoli takojšnje plačilo",
                allowManualItems = "Dovoli lastne postavke",
                allowPartialPayments = "Dovoli delna plačila",
                allowReminders = "Opomini",
                analyticsPeriodDays = "Obdobje analitike",
                bone = "Kost",
                category = "Kategorija",
                classId = "ID razreda",
                defaultDueDays = "Plačilni rok (dni)",
                depositPercent = "Odstotek predujma",
                difficulty = "Težavnost",
                estimateLifetimeHours = "Veljavnost predračuna (ure)",
                flow = "Potek vgradnje",
                grade = "Čin",
                gradeRules = "Pravila činov",
                item = "Predmet",
                kilometersToZero = "Kilometri do ničle",
                laborFee = "Strošek dela",
                laborMultiplier = "Množitelj dela",
                marginAdjustmentPercent = "Prilagoditev marže",
                marginPercent = "Marža %",
                maxDiscountPercent = "Največji popust",
                maximumInvoiceAmount = "Najvišji račun",
                maximumManualItems = "Največ lastnih postavk",
                maximumPrice = "Največ",
                maximumReminders = "Največ opominov",
                minimumInvoiceAmount = "Najnižji račun",
                minimumPartialPayment = "Najmanjše delno plačilo",
                minimumPrice = "Najmanj",
                multiplier = "Množitelj",
                partKey = "Ključ dela",
                priceType = "Vrsta cene",
                reminderFee = "Pristojbina za opomin",
                reminderGraceDays = "Obdobje odloga opomina",
                removeAfterUse = "Porabi predmet",
                repair = "Popravilo s kompletom",
                repairItem = "Predmet za popravilo",
                supplierSharePercent = "Dobavitelj %",
                taxPercent = "Davek na računu",
                transport = "Prevoz",
                upgrade = "Nadgradnja",
                maximumDiscountPercent = "Največji popust",
            },
            settingGroups = {
                antiExploit = {
                    label = "Zaščita pred zlorabami",
                },
                coach = {
                    label = "Telemetrijski svetovalec",
                },
                cooldownMultipliers = {
                    label = "Množitelji hlajenja",
                },
                crashFalloff = {
                    label = "Zmanjševanje po trku",
                },
                criticalEngine = {
                    label = "Pokvarjeni motor",
                },
                deformation = {
                    label = "Deformacija",
                },
                diagnostics = {
                    label = "Diagnostika",
                },
                fade = {
                    label = "Oslabitev zavor",
                },
                features = {
                    label = "Funkcije",
                },
                format = {
                    label = "Oblika",
                },
                frontalImpact = {
                    label = "Močan čelni trk",
                },
                heatMultipliers = {
                    label = "Množitelji segrevanja",
                },
                illegalMarket = {
                    label = "Nezakoniti trg",
                },
                integration = {
                    label = "Integracija",
                },
                lifetime = {
                    label = "Življenjska doba",
                },
                repairRestore = {
                    label = "Obnova ob popravilu",
                },
                risk = {
                    label = "Tveganje",
                },
                safety = {
                    label = "Preverjanje in varnost",
                },
                stages = {
                    label = "Stopnje pregrevanja",
                },
                tyreRepair = {
                    label = "Popravilo pnevmatik",
                },
                visuals = {
                    label = "Vizualni učinki",
                },
            },
            settingSections = {
                seasonalTyres = "Sezonski kompleti pnevmatik",
                electronicTuning = "Programska oprema motornega ECU",
                advancedPricing = "Napredno oblikovanje cen",
                brakeOverheating = "Pregrevanje zavor",
                carryItems = "Prenosljivi predmeti",
                firejobVehicleFires = "Požari vozil",
                handlingEditor = "Urejevalnik voznih lastnosti",
                instantTuning = "Takojšnje predelave",
                maintenanceNotifications = "Obvestila o vzdrževanju",
                mileageHud = "HUD za kilometrino",
                mobileDyno = "Mobilna merilna miza",
                oilLeaks = "Puščanje tekočin iz vozila",
                partsTheft = "Kraja delov",
                subscriptions = "Naročnine",
                tuning = "Predelave",
                vehicleCare = "Nega vozila",
                vehicleRegistry = "Dokazila o vozilu",
                wear = "Obraba",
                wheelDamage = "Poškodba kolesa",
            },
            settingSubsectionGroups = {
                handlingAdditional = "Dodatno",
                handlingAir = "Zrak",
                handlingGeneral = "Splošno",
                handlingRoad = "Cesta",
                handlingWater = "Voda",
            },
            settingSubsections = {
                mechanicHotkeys = "Tipkovne bližnjice",
                database = "Podatkovna zbirka",
                handlingEditorGeneral = "Nastavitve urejevalnika",
                handlingMaximumCBikeHandlingData = "Motocikel",
                handlingMaximumCBoatHandlingData = "Čoln",
                handlingMaximumCCarHandlingData = "Avtomobil",
                handlingMaximumCFlyingHandlingData = "Letalo",
                handlingMaximumCHandlingData = "Osnova vozila",
                handlingMaximumCSeaPlaneHandlingData = "Hidroplan",
                handlingMaximumCSpecialFlightHandlingData = "Posebni let",
                handlingMaximumCSubmarineHandlingData = "Podmornica",
                handlingMaximumCTrailerHandlingData = "Prikolica",
                handlingMaximumCVehicleWeaponHandlingData = "Orožja vozila",
                operation = "Delovanje",
                placementRules = "Pravila postavljanja",
                testFlow = "Potek preizkusa",
                tuning = "Možnosti takojšnjih predelav",
            },
            settingValues = {
                air_filter = "Zračni filter",
                brake_fluid = "Zavorna tekočina",
                brake_pads = "Zavorne ploščice",
                catalytic_converter = "Katalizator",
                clutch = "Sklopka",
                coolant = "Hladilna tekočina",
                engine_oil = "Motorno olje",
                inverter = "Močnostni pretvornik",
                spark_plugs = "Vžigalne svečke",
                suspension = "Vzmetenje",
                traction_battery = "Pogonska baterija",
                transmission_fluid = "Olje menjalnika",
                tyres = "Pnevmatike",
                vehicleClass_0 = "Kompaktni avtomobili",
                vehicleClass_1 = "Limuzine",
                vehicleClass_10 = "Industrijska vozila",
                vehicleClass_11 = "Delovna vozila",
                vehicleClass_12 = "Kombiji",
                vehicleClass_13 = "Kolesa",
                vehicleClass_14 = "Čolni",
                vehicleClass_15 = "Helikopterji",
                vehicleClass_16 = "Letala",
                vehicleClass_17 = "Vozila javnih služb",
                vehicleClass_18 = "Intervencijska vozila",
                vehicleClass_19 = "Vojaška vozila",
                vehicleClass_2 = "SUV-ji",
                vehicleClass_20 = "Gospodarska vozila",
                vehicleClass_21 = "Vlaki",
                vehicleClass_22 = "Vozila z odprtimi kolesi",
                vehicleClass_3 = "Kupeji",
                vehicleClass_4 = "Muscle avtomobili",
                vehicleClass_5 = "Klasični športni avtomobili",
                vehicleClass_6 = "Športni avtomobili",
                vehicleClass_7 = "Superšportniki",
                vehicleClass_8 = "Motocikli",
                vehicleClass_9 = "Terensko",
            },
            settings = {
                seasonalTyresReuseLaborCost = {
                    label = "Strošek montaže shranjenega kompleta",
                    description = "Strošek dela za montažo že lastnega kompleta pnevmatik, ko je napredno oblikovanje cen izklopljeno.",
                },
                seasonalTyresEnabled = {
                    label = "Sezonski kompleti pnevmatik",
                    description = "Omogoči ponovno uporabne komplete pnevmatik in fizično montažo s filo_bolt.",
                },
                seasonalTyresSeason = {
                    label = "Trenutni letni čas",
                    description = "Ročno izberi letni čas za celoten strežnik; izbira se ohrani po ponovnem zagonu.",
                    options = {
                        summer = "Poletje",
                        winter = "Zima",
                    },
                },
                seasonalTyresBoltDuration = {
                    label = "Čas vrtenja vijaka (ms)",
                    description = "Čas, potreben za odvijanje ali privijanje enega vijaka.",
                },
                seasonalTyresTimeout = {
                    label = "Časovna omejitev miniigre (ms)",
                    description = "Najdaljše trajanje ene seje dela s kolesnimi vijaki.",
                },
                seasonalTyresLayouts = {
                    label = "Preglasitve razporeditve koles",
                    description = "Položaji in indeksi koles po modelih za nestandardna vozila.",
                },
                seasonalTyres_summer_summer_grip = {
                    label = "Letne pnevmatike / poletje: oprijem",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_summer_summer_wear = {
                    label = "Letne pnevmatike / poletje: obraba",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_summer_winter_grip = {
                    label = "Letne pnevmatike / zima: oprijem",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_summer_winter_wear = {
                    label = "Letne pnevmatike / zima: obraba",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_winter_summer_grip = {
                    label = "Zimske pnevmatike / poletje: oprijem",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_winter_summer_wear = {
                    label = "Zimske pnevmatike / poletje: obraba",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_winter_winter_grip = {
                    label = "Zimske pnevmatike / zima: oprijem",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_winter_winter_wear = {
                    label = "Zimske pnevmatike / zima: obraba",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_allseason_summer_grip = {
                    label = "Celoletne pnevmatike / poletje: oprijem",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_allseason_summer_wear = {
                    label = "Celoletne pnevmatike / poletje: obraba",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_allseason_winter_grip = {
                    label = "Celoletne pnevmatike / zima: oprijem",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                seasonalTyres_allseason_winter_wear = {
                    label = "Celoletne pnevmatike / zima: obraba",
                    description = "Množitelj glede na nespremenjeno osnovo vozila.",
                },
                vehiclePriceSource = {
                    label = "Vir cen vozil",
                    description = "Samodejno: ESX SQL; katalog vozil QBCore/Qbox. Podatkovna zbirka: nastavljena tabela SQL v vsakem ogrodju.",
                    options = {
                        auto = "Samodejno (ogrodje)",
                        database = "Podatkovna zbirka",
                    },
                },
                vehiclePriceTable = {
                    label = "Tabela cen vozil",
                    description = "Tabela z nakupnimi cenami, npr. dealership_vehicles (JG).",
                },
                vehiclePriceModelColumn = {
                    label = "Stolpec imen za ustvarjanje vozil",
                    description = "Stolpec z imeni za ustvarjanje vozil, npr. spawn_code (JG), ne s prikaznimi imeni.",
                },
                vehiclePricePriceColumn = {
                    label = "Stolpec cen",
                    description = "Številski stolpec nakupnih cen, npr. price.",
                },
                vehiclePriceHashColumn = {
                    label = "Stolpec zgoščenk modelov (izbirno)",
                    description = "Izbirni številski stolpec zgoščenk, npr. hashkey (JG). Pusti prazno za izračun zgoščenk iz imen modelov.",
                },
                addRevenueToSociety = {
                    description = "Denar plačanih nalogov za predelave nakaži na račun podjetja poklica za predelave.",
                    label = "Nakaži prihodke podjetju",
                },
                advancedPricingAlwaysAvailableItemCategories = {
                    description = "Kategorije trgovine z dostavo delov, ki ostanejo prosto dostopne za nakup ob vklopljenem naprednem oblikovanju cen. Primerjava prezre velikost črk in presledke.",
                    itemLabel = "Kategorija",
                    label = "Vedno dostopne kategorije",
                },
                advancedPricingAlwaysAvailableItemsEnabled = {
                    description = "Nastavljene izdelke iz izbranih kategorij ohrani na voljo brez naloga za predelavo in jih ovrednoti z dinamičnim dobaviteljskim sistemom.",
                    label = "Vedno dostopni izdelki trgovine",
                },
                advancedPricingAnalyticsPeriodDays = {
                    description = "Število dni, prikazanih v analizi dobička na tablici.",
                    label = "Obdobje analitike",
                },
                advancedPricingCategoryRules = {
                    description = "Dobaviteljski delež, marža, delo in cenovne meje po kategorijah predelav.",
                    label = "Pravila kategorij",
                },
                advancedPricingDefaultMarginPercent = {
                    description = "Privzeta marža mehanika pred prilagoditvami razreda in čina.",
                    label = "Privzeta marža",
                },
                advancedPricingDifficultyRules = {
                    description = "Dodatni strošek dela za vsako zahtevnost predelave.",
                    label = "Pravila zahtevnosti",
                },
                advancedPricingEnabled = {
                    description = "Ponudbe predelav za stranke izračunaj na strežniku iz materialnih stroškov, marž, dela in davka.",
                    label = "Omogoči napredno oblikovanje cen",
                },
                advancedPricingRequireOrderProcurement = {
                    description = "Ko je dostava delov omogočena, zahtevaj nakup delov pri Dynasty za vsak nalog za predelavo. Izklopi za uporabo delov iz nastavljenega inventarja ali skladišča podjetja. Materialni stroški ostanejo v ponudbi za stranko.",
                    label = "Zahtevaj nakupe pri Dynasty za posamezni nalog",
                },
                advancedPricingInventoryBaseStock = {
                    description = "Običajna navidezna zaloga za vsak dobaviteljev izdelek.",
                    label = "Osnovna zaloga",
                },
                advancedPricingInventoryDemandDecayPerDay = {
                    description = "Točke povpraševanja, odstranjene za vsak pretečeni dan.",
                    label = "Dnevno upadanje povpraševanja",
                },
                advancedPricingInventoryDemandMarkupPerUnitPercent = {
                    description = "Dobaviteljski pribitek za vsako točko povpraševanja.",
                    label = "Pribitek povpraševanja na enoto",
                },
                advancedPricingInventoryEnabled = {
                    description = "Zvišaj dobaviteljske cene ob nizki navidezni zalogi ali velikem povpraševanju.",
                    label = "Dinamična dobaviteljska zaloga",
                },
                advancedPricingInventoryLowStockMarkupPercent = {
                    description = "Največji dobaviteljski pribitek zaradi nizke zaloge.",
                    label = "Pribitek za nizko zalogo",
                },
                advancedPricingInventoryLowStockThreshold = {
                    description = "Raven zaloge, pod katero začne veljati cena zaradi pomanjkanja.",
                    label = "Prag nizke zaloge",
                },
                advancedPricingInventoryMaximumDemandMarkupPercent = {
                    description = "Zgornja meja pribitka zaradi povpraševanja.",
                    label = "Največji pribitek povpraševanja",
                },
                advancedPricingInventoryRestockPerDay = {
                    description = "Navidezne enote, dodane za vsak pretečeni dan.",
                    label = "Dnevno obnavljanje zaloge",
                },
                advancedPricingMaximumDiscountPercent = {
                    description = "Splošna zgornja meja popusta za mehanične račune.",
                    label = "Največji popust",
                },
                advancedPricingMaximumMarginPercent = {
                    description = "Najvišja dovoljena marža mehanika.",
                    label = "Največja marža",
                },
                advancedPricingMaximumRetailPrice = {
                    description = "Splošna zgornja cenovna meja za del predelave.",
                    label = "Najvišja prodajna cena",
                },
                advancedPricingMechanicGradeRules = {
                    description = "Meje pribitka, dela in popusta glede na čin mehanika.",
                    label = "Pravila činov mehanikov",
                },
                advancedPricingMinimumMarginPercent = {
                    description = "Najnižja dovoljena marža mehanika.",
                    label = "Najmanjša marža",
                },
                advancedPricingMinimumRetailPrice = {
                    description = "Splošna spodnja cenovna meja za del predelave.",
                    label = "Najnižja prodajna cena",
                },
                advancedPricingPreviewCompactValue = {
                    description = "Vrednost vozila za primer kompaktnega avtomobila.",
                    label = "Vrednost kompaktnega vozila v predogledu",
                },
                advancedPricingPreviewCostPercent = {
                    description = "Primer odstotka stroška predelave, uporabljen v predogledu v živo.",
                    label = "Delež predelave v predogledu",
                },
                advancedPricingPreviewSportsValue = {
                    description = "Vrednost vozila za primer športnega avtomobila.",
                    label = "Vrednost športnega vozila v predogledu",
                },
                advancedPricingPreviewSuperValue = {
                    description = "Vrednost vozila za primer superšportnika.",
                    label = "Vrednost superšportnika v predogledu",
                },
                advancedPricingQuoteLifetimeMinutes = {
                    description = "Minute do ponovnega izračuna neplačane ponudbe.",
                    label = "Veljavnost ponudbe",
                },
                advancedPricingReturnRefundPercent = {
                    description = "Odstotek vračila za naročeni del, vezan na nalog.",
                    label = "Vračilo kupnine ob vrnitvi",
                },
                advancedPricingRoundingStep = {
                    description = "Vsako nabavno postavko Dynasty zaokroži na ta denarni korak.",
                    label = "Korak zaokroževanja dobavitelja",
                },
                advancedPricingSupplierSharePercent = {
                    description = "Odstotek cene dela za stranko, ki ga zaračuna Dynasty Auto Supply.",
                    label = "Delež dobavitelja",
                },
                advancedPricingTaxPercent = {
                    description = "Odstotek davka, ločeno shranjen v obračunu cen.",
                    label = "Davek",
                },
                advancedPricingVehicleClassRules = {
                    description = "Prilagoditve marže in dela po razredih vozil GTA.",
                    label = "Pravila razredov vozil",
                },
                brakeOverheatingCooldownBrakeUpgradeMultipliers = {
                    label = "Množitelji hlajenja po nadgradnjah zavor",
                },
                brakeOverheatingCooldownClassMultipliers = {
                    label = "Množitelji hlajenja po razredih vozil",
                },
                brakeOverheatingCoolingDelayMs = {
                    description = "Zamik v milisekundah po zaviranju do začetka aktivnega hlajenja.",
                    label = "Zamik hlajenja",
                },
                brakeOverheatingCoolingPerSecond = {
                    description = "Toplota, odvedena na sekundo, ko zavora ni v uporabi.",
                    label = "Hitrost hlajenja",
                },
                brakeOverheatingCriticalThreshold = {
                    description = "Raven toplote, pri kateri se lahko pojavijo iskre in kratkotrajna oslabitev zavor.",
                    label = "Kritični prag",
                },
                brakeOverheatingFadeChancePerSecond = {
                    description = "Verjetnost od 0 do 1 za kratko odpoved zaviranja pri kritični temperaturi.",
                    label = "Verjetnost oslabitve na sekundo",
                },
                brakeOverheatingFadeCooldownMs = {
                    label = "Premor med oslabitvami",
                },
                brakeOverheatingFadeMaximumDurationMs = {
                    label = "Najdaljše trajanje oslabitve",
                },
                brakeOverheatingFadeMinimumDurationMs = {
                    label = "Najkrajše trajanje oslabitve",
                },
                brakeOverheatingHeatBrakeUpgradeMultipliers = {
                    label = "Množitelji segrevanja po nadgradnjah zavor",
                },
                brakeOverheatingHeatClassMultipliers = {
                    label = "Množitelji segrevanja po razredih vozil",
                },
                brakeOverheatingHeatGainPerSecond = {
                    description = "Osnovna pridobljena toplota na sekundo med zaviranjem pri referenčni hitrosti.",
                    label = "Prirast toplote",
                },
                brakeOverheatingHotThreshold = {
                    label = "Prag vročine",
                },
                brakeOverheatingMinimumSpeedKmh = {
                    description = "Najnižja hitrost vozila v km/h, pri kateri zaviranje ustvarja toploto.",
                    label = "Najnižja hitrost segrevanja zavor",
                },
                brakeOverheatingReferenceSpeedKmh = {
                    description = "Hitrost v km/h, pri kateri se uporabi nastavljeni osnovni prirast toplote.",
                    label = "Referenčna hitrost",
                },
                brakeOverheatingSparkMaximumIntervalMs = {
                    label = "Najdaljši interval iskrenja",
                },
                brakeOverheatingSparkMinimumIntervalMs = {
                    label = "Najkrajši interval iskrenja",
                },
                brakeOverheatingVisualDistance = {
                    description = "Največja razdalja v metrih za prikaz žarenja in isker.",
                    label = "Razdalja prikaza",
                },
                brakeOverheatingWarmThreshold = {
                    label = "Prag segretosti",
                },
                carryItems = {
                    description = "Dostavljeni deli, ki naj postanejo fizični prenosljivi predmeti.",
                    fields = {
                        transport = {
                            options = {
                                engine_lift = "Dvigalo za motor",
                                forklift = "Viličar",
                                hand = "V rokah",
                            },
                        },
                    },
                    itemLabel = "Prenosljivi predmet",
                    label = "Prenosljivi predmeti",
                },
                ecuEngineTorqueStage1 = {
                    description = "1.00 ne poveča moči; 1.10 doda 10% navora. Velja za vozila s to stopnjo ECU.",
                    label = "Množitelj navora stopnje 1",
                },
                ecuEngineTorqueStage2 = {
                    description = "1.00 ne poveča moči; 1.10 doda 10% navora. Velja za vozila s to stopnjo ECU.",
                    label = "Množitelj navora stopnje 2",
                },
                ecuEngineTorqueStage3 = {
                    description = "1.00 ne poveča moči; 1.10 doda 10% navora. Velja za vozila s to stopnjo ECU.",
                    label = "Množitelj navora stopnje 3",
                },
                ecuEngineTorqueStage4 = {
                    description = "1.00 ne poveča moči; 1.10 doda 10% navora. Velja za vozila s to stopnjo ECU.",
                    label = "Množitelj navora stopnje 4",
                },
                fakePlatesAudit = {
                    label = "Dnevnik nadzora",
                },
                fakePlatesBlacklist = {
                    description = "Prepovedane besede ali deli besed, ki ne smejo biti na lažnih tablicah.",
                    label = "Črni seznam",
                },
                fakePlatesBlankPlateItem = {
                    description = "Material za izdelavo ali trgovino v gospodarskih procesih lažnih tablic.",
                    label = "Predmet prazne tablice",
                },
                fakePlatesCooldownMinutes = {
                    label = "Čakalni čas v minutah",
                },
                fakePlatesCrashFalloffChance = {
                    label = "Verjetnost odpadanja",
                },
                fakePlatesCrashFalloffEnabled = {
                    label = "Omogoči odpadanje pri trku",
                },
                fakePlatesCrashFalloffMinSpeedKmh = {
                    label = "Najnižja hitrost trka",
                },
                fakePlatesEnabled = {
                    description = "Igralcem dovoli uporabo kompletov lažnih tablic na vozilih.",
                    label = "Omogoči lažne tablice",
                },
                fakePlatesExpireMinutes = {
                    description = "0 ohrani lažne tablice aktivne, dokler jih ne odstrani ponastavitev ali obravnava ponovnega zagona.",
                    label = "Potek v minutah",
                },
                fakePlatesExpireOnRestart = {
                    label = "Potek ob ponovnem zagonu",
                },
                fakePlatesIllegalMarketAccount = {
                    label = "Plačilni račun",
                },
                fakePlatesIllegalMarketEnabled = {
                    label = "Omogoči nezakoniti trg",
                },
                fakePlatesIllegalMarketPrice = {
                    label = "Cena na nezakonitem trgu",
                },
                fakePlatesIllegalMarketRiskMultiplier = {
                    label = "Množitelj tveganja",
                },
                fakePlatesInstallDurationMs = {
                    label = "Trajanje namestitve v ms",
                },
                fakePlatesItem = {
                    description = "Predmet za enkratno uporabo, ki začne postopek nameščanja lažne tablice.",
                    label = "Predmet kompleta lažne tablice",
                },
                fakePlatesMaxLength = {
                    label = "Največja dolžina",
                },
                fakePlatesMaxVehicleDistance = {
                    label = "Razdalja do vozila",
                },
                fakePlatesMinLength = {
                    label = "Najmanjša dolžina",
                },
                fakePlatesPattern = {
                    description = "Vzorec Lua za preverjanje besedila lažne tablice, na primer ^[A-Z0-9]+$.",
                    label = "Vzorec Lua",
                },
                fakePlatesPlateInstallDistance = {
                    label = "Razdalja do mesta tablice",
                },
                fakePlatesPreventDuplicateDisplayPlates = {
                    label = "Blokiraj podvojene aktivne lažne tablice",
                },
                fakePlatesPrinterItem = {
                    description = "Orodje za izdelavo ali trgovino v gospodarskih procesih lažnih tablic.",
                    label = "Predmet tiskalnika tablic",
                },
                fakePlatesRequireEngineOff = {
                    label = "Motor mora biti ugasnjen",
                },
                fakePlatesRequireOwnerOrKeys = {
                    description = "Pred dovoljenjem za namestitev uporabi Config.Functions.CanApplyFakePlate.",
                    label = "Zahtevaj lastništvo ali ključe",
                },
                fakePlatesRequireStopped = {
                    label = "Vozilo mora mirovati",
                },
                fakePlatesResetOnGarageStore = {
                    description = "Rezervirano za povezave z garažami, ki kličejo dogodek ali izvoz ponastavitve.",
                    label = "Ponastavi ob shranitvi v garažo",
                },
                fakePlatesRiskCharacters = {
                    label = "Znaki za tipkarske napake",
                },
                fakePlatesRiskEnabled = {
                    label = "Omogoči tveganje tipkarskih napak",
                },
                fakePlatesRiskTypoChance = {
                    label = "Verjetnost tipkarske napake",
                },
                fallbackVehicleValue = {
                    description = "Vrednost, uporabljena, ko cene vozila ni mogoče določiti.",
                    label = "Nadomestna vrednost vozila",
                },
                firejobVehicleFiresCriticalChance = {
                    description = "Verjetnost od 0 do 1, ko motor ostane v kritičnem stanju.",
                    label = "Verjetnost požara kritično poškodovanega motorja",
                },
                firejobVehicleFiresCriticalCooldownSeconds = {
                    description = "Sekunde do možnosti ponovnega požara pokvarjenega motorja.",
                    label = "Premor med požari kritičnega motorja",
                },
                firejobVehicleFiresCriticalDelayMs = {
                    description = "Zamik v milisekundah do možnega vžiga pokvarjenega motorja.",
                    label = "Zamik kritičnega motorja v ms",
                },
                firejobVehicleFiresCriticalEnabled = {
                    description = "Kritično poškodovanim motorjem dovoli, da po zamiku sprožijo požar vozila v Firejob.",
                    label = "Vžig pokvarjenih motorjev",
                },
                firejobVehicleFiresCriticalSmokeDensity = {
                    description = "Gostota dima pri zahtevah za požar pokvarjenega motorja.",
                    label = "Gostota dima kritičnega motorja",
                },
                firejobVehicleFiresEnabled = {
                    description = "Sistemom poškodb Mechanicjob dovoli zahtevati požare vozil iz Firejob.",
                    label = "Omogoči požare vozil Firejob",
                },
                firejobVehicleFiresForwardMotionRatio = {
                    description = "Zahtevani delež gibanja naprej od 0 do 1.",
                    label = "Delež gibanja naprej",
                },
                firejobVehicleFiresImpactChance = {
                    description = "Verjetnost od 0 do 1, da ustrezen trk sproži požar.",
                    label = "Verjetnost požara pri trku",
                },
                firejobVehicleFiresImpactCooldownSeconds = {
                    description = "Sekunde do možnosti ponovnega požara zaradi trka.",
                    label = "Premor med požari zaradi trka",
                },
                firejobVehicleFiresImpactEnabled = {
                    description = "Močnim čelnim trkom dovoli zahtevati požar vozila v Firejob.",
                    label = "Vžig po hudih trkih",
                },
                firejobVehicleFiresImpactSmokeDensity = {
                    description = "Gostota dima pri zahtevah za požar zaradi trka.",
                    label = "Gostota dima pri trku",
                },
                firejobVehicleFiresIntegrationMode = {
                    description = "Samodejno uporablja nastavljeni vir Firejob; Onemogočeno prepreči, da bi Mechanicjob ustvarjal požare.",
                    label = "Način povezave",
                    options = {
                        automatic = "Samodejno",
                        disabled = "Onemogočeno",
                    },
                },
                firejobVehicleFiresMinBodyHealthLoss = {
                    description = "Najmanjša izguba stanja karoserije pri trku.",
                    label = "Najmanjša poškodba karoserije",
                },
                firejobVehicleFiresMinEngineHealthLoss = {
                    description = "Najmanjša izguba stanja motorja pri trku.",
                    label = "Najmanjša poškodba motorja",
                },
                firejobVehicleFiresMinFrontDeformation = {
                    description = "Z 0 onemogoči to preverjanje deformacije.",
                    label = "Najmanjša sprednja deformacija",
                },
                firejobVehicleFiresMinImpactSpeedKmh = {
                    description = "Najnižja hitrost pred trkom v km/h.",
                    label = "Najnižja hitrost trka",
                },
                firejobVehicleFiresMinSpeedDropKmh = {
                    description = "Zahtevana izguba hitrosti v km/h med trkom.",
                    label = "Najmanjša izguba hitrosti",
                },
                firejobVehicleFiresResource = {
                    description = "Vir, ki prejema zahteve za požare vozil.",
                    label = "Vir Firejob",
                },
                firejobVehicleFiresServerEvent = {
                    description = "Notranji strežniški dogodek, s katerim mehanični odjemalec zahteva požar vozila v Firejob.",
                    label = "Mehanični strežniški dogodek",
                },
                freeVehicles = {
                    description = "Imena modelov vozil, ki prejmejo brezplačne naloge za predelave.",
                    itemLabel = "Model vozila",
                    label = "Vozila z brezplačnimi predelavami",
                },
                handlingEditorBlockCriticalValidation = {
                    description = "Prepreči uveljavitev, dokler obstaja kritični spor voznih lastnosti.",
                    label = "Blokiraj kritične ugotovitve",
                },
                handlingEditorCoachMinimumBrakeDeceleration = {
                    description = "Pričakovani največji pojemek v m/s² pri končanem zavornem preizkusu.",
                    label = "Najmanjši zavorni pojemek",
                },
                handlingEditorCoachMinimumSamples = {
                    description = "Število izmerjenih vzorcev, potrebno, preden telemetrijski svetovalec oceni preizkus.",
                    label = "Najmanj vzorcev",
                },
                handlingEditorCoachWheelSlipWarningKmh = {
                    description = "Izmerjena hitrost zdrsa koles v km/h, pri kateri se poroča o izgubi oprijema.",
                    label = "Opozorilo o zdrsu koles",
                },
                handlingEditorDefaultTab = {
                    description = "Stran, izbrana ob vsakem odprtju samostojnega urejevalnika voznih lastnosti.",
                    label = "Začetna stran",
                    options = {
                        advanced = "Napredno",
                        export = "Izvozi",
                        flags = "Zastavice",
                        fleet = "Flota",
                        inspector = "Plasti",
                        profiles = "Profili",
                        simple = "Preprosto",
                        telemetry = "Telemetrija",
                    },
                },
                handlingEditorFieldDocumentationEnabled = {
                    description = "Za vsako vozno lastnost zagotovi učinek, referenčno območje, simptome, povezana polja in podporo za uveljavitev v živo.",
                    label = "Dokumentacija polj",
                },
                handlingEditorFieldMaximum = {
                    description = "Stroga najvišja vrednost, ki jo urejevalnik sprejme za to polje voznih lastnosti.",
                },
                handlingEditorFlagSearchEnabled = {
                    description = "Išči in filtriraj imena zastavic, učinke, položaje bitov in šestnajstiške maske.",
                    label = "Iskanje zastavic",
                },
                handlingEditorFleetManagerEnabled = {
                    description = "Išči, pregleduj, razširjaj in obnavljaj pravila voznih lastnosti za modele in registrske oznake.",
                    label = "Upravljavec voznega parka",
                },
                handlingEditorFocusKey = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Nazaj v urejevalnik voznih lastnosti",
                },
                handlingEditorLayerInspectorEnabled = {
                    description = "Za vsako polje prikaži osnovo vozila, vgrajene predelave po meri, pravilo modela, pravilo registrske oznake in trenutni osnutek urejevalnika.",
                    label = "Pregledovalnik plasti",
                },
                handlingEditorMaxFleetResults = {
                    description = "Največje število pravil modelov in registrskih oznak, naloženih v upravljavec voznega parka.",
                    label = "Omejitev rezultatov voznega parka",
                },
                handlingEditorMaxProfileRevisions = {
                    description = "Največje število ohranjenih revizij posameznega profila.",
                    label = "Revizije profilov",
                },
                handlingEditorMaxWorkspacesPerAdmin = {
                    description = "Največje število poimenovanih delovnih prostorov za posameznega skrbnika.",
                    label = "Osebni delovni prostori",
                },
                handlingEditorPayloadWarningBytes = {
                    description = "Število kodiranih bajtov, nad katerim se zahteva, odgovor ali posnetek urejevalnika prijavi kot velik.",
                    label = "Prag velikih podatkovnih paketov",
                },
                handlingEditorPerformanceChecksEnabled = {
                    description = "Meri operacije urejevalnika in prek Sky.Debug opozori ob prekoračitvi nastavljenih omejitev.",
                    label = "Preverjanje zmogljivosti",
                },
                handlingEditorPerformanceSummaryIntervalMs = {
                    description = "Milisekunde med združenimi povzetki operacij, ko je omogočeno podrobno razhroščevalno beleženje.",
                    label = "Interval povzetkov",
                },
                handlingEditorPerformanceWarningMs = {
                    description = "Milisekunde, po katerih se izmerjena operacija urejevalnika voznih lastnosti prijavi kot počasna.",
                    label = "Prag počasnih operacij",
                },
                handlingEditorProfileVersioningEnabled = {
                    description = "Ustvari sledljivo revizijo ob vsaki posodobitvi ali obnovitvi deljenega profila.",
                    label = "Različice profilov",
                },
                handlingEditorSliderMaximumDeviationPercent = {
                    description = "Največji odstotek premika številskega drsnika nad ali pod zajeto osnovo vozila. Neposredni vnos in uvoz XML ostaneta brez izgub. Neprivzeta najvišja vrednost polja preglasi zgornjo mejo drsnika.",
                    label = "Največji odmik drsnika",
                },
                handlingEditorTelemetryCoachEnabled = {
                    description = "Iz izmerjenih podatkov cestnega preizkusa ustvari pregledna priporočila na podlagi pravil.",
                    label = "Telemetrijski svetovalec",
                },
                handlingEditorValidatorEnabled = {
                    description = "Zaznaj nevarne ali nasprotujoče kombinacije pred uveljavitvijo voznih lastnosti.",
                    label = "Preverjevalnik voznih lastnosti",
                },
                handlingEditorWorkspacesEnabled = {
                    description = "Skrbnikom dovoli shranjevanje poimenovanih zasebnih osnutkov urejevalnika.",
                    label = "Osebni delovni prostori",
                },
                instantTuningAllowedJobs = {
                    description = "Izbirni splošni seznam dovoljenih poklicev. Pusti prazno za dostop vsem, razen če je omogočena omejitev samo na mehanike.",
                    itemLabel = "Ime poklica",
                    label = "Dovoljeni poklici",
                },
                instantTuningBlipColor = {
                    description = "ID barve oznake GTA na zemljevidu.",
                    label = "Barva oznake na zemljevidu",
                },
                instantTuningBlipEnabled = {
                    description = "Prikaži oznake lokacij takojšnjih predelav na zemljevidu.",
                    label = "Omogoči oznako na zemljevidu",
                },
                instantTuningBlipName = {
                    description = "Ime oznake na zemljevidu.",
                    label = "Ime oznake na zemljevidu",
                },
                instantTuningBlipSprite = {
                    description = "ID ikone oznake GTA na zemljevidu.",
                    label = "Ikona oznake na zemljevidu",
                },
                instantTuningForceMarkerInteraction = {
                    description = "Uporabi interakcijo z oznako in tipko E tudi ob omogočeni podpori za ciljanje.",
                    label = "Prisili interakcijo prek oznake",
                },
                instantTuningInteractionDistance = {
                    description = "Privzeta razdalja za uporabo točk takojšnjih predelav.",
                    label = "Interakcijska razdalja",
                },
                instantTuningLabel = {
                    description = "Privzeto besedilo na točkah takojšnjih predelav.",
                    label = "Privzeta oznaka",
                },
                instantTuningLocations = {
                    description = "Točke takojšnjih predelav. Z razdaljo 0 podeduješ privzeto razdaljo interakcije.",
                    itemLabel = "Lokacije",
                    label = "Lokacije",
                },
                instantTuningMarkerEnabled = {
                    description = "Na lokacijah takojšnjih predelav izriši oznako v svetu.",
                    label = "Omogoči oznako v svetu",
                },
                instantTuningMarkerType = {
                    description = "Vrsta oznake GTA za lokacije takojšnjih predelav.",
                    label = "Vrsta markerja",
                },
                instantTuningMechanicOnly = {
                    description = "Vse lokacije takojšnjih predelav omeji na nastavljene mehanične poklice.",
                    label = "Samo mehaniki",
                },
                instantTuningRepairEnabled = {
                    label = "Popravilo vozila",
                    description = "Na lokacijah takojšnjih predelav ponudi popravilo vozila.",
                },
                instantTuningRepairPrice = {
                    label = "Cena popravila",
                    description = "Fiksna cena popravila brez množitelja cene predelave.",
                },
                instantTuningWashEnabled = {
                    label = "Pranje vozila",
                    description = "Na lokacijah takojšnjih predelav ponudi pranje vozila.",
                },
                instantTuningWashPrice = {
                    label = "Cena pranja",
                    description = "Fiksna cena pranja brez množitelja cene predelave.",
                },
                instantTuningPriceMultiplier = {
                    description = "Množitelj cen takojšnjih predelav.",
                    label = "Cenovni množitelj",
                },
                instantTuningProfile = {
                    description = "Nastavi možnosti predelav, ki so na voljo na točkah takojšnjih predelav.",
                    label = "Možnosti takojšnjih predelav",
                },
                maintenanceNotificationsCooldownMinutes = {
                    description = "Najmanj minut, preden lahko isto vozilo sproži nov opomnik za vzdrževanje.",
                    label = "Premor med obvestili",
                },
                maintenanceNotificationsEnabled = {
                    description = "Obvesti lastnike vozil, ko obrabni del doseže prag vzdrževanja.",
                    label = "Omogočeno",
                },
                maintenanceNotificationsThreshold = {
                    description = "Odstotek preostalega stanja, pri katerem ali pod katerim je potrebno vzdrževanje.",
                    label = "Prag potrebnega vzdrževanja",
                },
                mechanicCatalyticConverterCATALYTICACTIONCONTROL = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Kraja katalizatorja · E",
                },
                mechanicCatalyticConverterCATALYTICCANCELCONTROL = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Kraja katalizatorja · X",
                },
                mechanicDynoControl172 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · UP",
                },
                mechanicDynoControl173 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · DOWN",
                },
                mechanicDynoControl174 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · LEFT",
                },
                mechanicDynoControl175 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · RIGHT",
                },
                mechanicDynoControl177 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · BACK",
                },
                mechanicDynoControl38 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · E",
                },
                mechanicDynoControl45 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · R",
                },
                mechanicDynoControl47 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Merilna miza · G",
                },
                mechanicSprayPaintControl200 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Lakiranje s pršilko · ESCAPE",
                },
                mechanicSprayPaintControl202 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Lakiranje s pršilko · ESCAPE",
                },
                mechanicVehicleCareControl200 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Nega vozila · ESCAPE",
                },
                mechanicVehicleCareControl202 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Nega vozila · ESCAPE",
                },
                mechanicVehiclePushINPUTCONTEXT = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Potiskanje vozila · E",
                },
                mechanicVehiclePushINPUTMOVEDOWN = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Potiskanje vozila · S",
                },
                mechanicVehiclePushINPUTMOVELEFT = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Potiskanje vozila · A",
                },
                mechanicVehiclePushINPUTMOVERIGHT = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Potiskanje vozila · D",
                },
                mechanicVehiclePushINPUTMOVEUP = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Potiskanje vozila · W",
                },
                mechanicVehiclePushINPUTSPRINT = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Potiskanje vozila · LSHIFT",
                },
                mechanicWheelChangeControl200 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Menjava koles · ESCAPE",
                },
                mechanicWheelChangeControl202 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Menjava koles · ESCAPE",
                },
                mechanicWheelChangeControl22 = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Menjava koles · SPACE",
                },
                mechanicWheelTheftWHEELTHEFTACTIONCONTROL = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Kraja koles · E",
                },
                mechanicWheelTheftWHEELTHEFTCANCELCONTROL = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Kraja koles · X",
                },
                mileageHudDigits = {
                    description = "Število števk, prikazanih v prikazu kilometrine HUD.",
                    label = "Števke",
                },
                mileageHudPosition = {
                    description = "Povleci predogled prikaza kilometrine HUD na želeni položaj zaslona.",
                    label = "Položaj",
                },
                mobileDynoConsumeItem = {
                    description = "Po uspešni postavitvi odstrani en predmet.",
                    label = "Porabi predmet",
                },
                mobileDynoCooldownMs = {
                    label = "Trajanje ohlajanja",
                },
                mobileDynoCountdownMs = {
                    label = "Začetno odštevanje",
                },
                mobileDynoDuiDistance = {
                    label = "Razdalja prikaza plošče",
                },
                mobileDynoFanInteractionDistance = {
                    description = "Razdalja v metrih za uporabo fizičnega stikala med hladilnimi ventilatorji.",
                    label = "Razdalja krmilnika ventilatorjev",
                },
                mobileDynoFullLoadDurationMs = {
                    description = "Milisekunde pri vzdrževani polni obremenitvi v profilih, ki vključujejo fazo polne obremenitve.",
                    label = "Trajanje polne obremenitve",
                },
                mobileDynoHistoryLimit = {
                    label = "Omejitev zgodovine",
                },
                mobileDynoInteractionDistance = {
                    label = "Razdalja interakcije s ploščo",
                },
                mobileDynoItemUseEnabled = {
                    description = "Dovoli postavljanje z uporabo predmetov merilne mize in zaslona.",
                    label = "Postavljanje s predmeti",
                },
                mobileDynoMaxActiveSessions = {
                    label = "Omejitev aktivnih sej",
                },
                mobileDynoMaxVehicleDistance = {
                    label = "Razdalja zajema vozila",
                },
                mobileDynoMonitorItem = {
                    description = "Predmet inventarja za postavitev zaslona rezultatov.",
                    label = "Predmet zaslona",
                },
                mobileDynoPersistItems = {
                    description = "Nove postavitve predmetov ohrani po ponovnem zagonu strežnika.",
                    label = "Shrani postavitve",
                },
                mobileDynoPickupDistance = {
                    description = "Največja razdalja v metrih za pobiranje opreme.",
                    label = "Razdalja pobiranja",
                },
                mobileDynoPlacementMaxHeightSpread = {
                    description = "Največje dovoljeno odstopanje višine tal v metrih med vsemi merilnimi točkami odtisa merilne mize.",
                    label = "Največje višinsko odstopanje",
                },
                mobileDynoPlacementMaxSlopeDegrees = {
                    description = "Največji dovoljeni naklon tal v stopinjah na odtisu merilne mize.",
                    label = "Največji naklon postavitve",
                },
                mobileDynoRequireOnDuty = {
                    description = "Za postavljanje in upravljanje zahtevaj, da so mehaniki v službi.",
                    label = "Zahtevaj prijavo v službo",
                },
                mobileDynoResultDuiDistance = {
                    description = "Največja razdalja v metrih za izris ločenega zaslona rezultatov.",
                    label = "Razdalja prikaza rezultatov",
                },
                mobileDynoReturnItem = {
                    description = "Ob pobiranju opreme vrni porabljeni predmet.",
                    label = "Vrni predmet",
                },
                mobileDynoStationItem = {
                    description = "Predmet inventarja za postavitev merilne mize.",
                    label = "Predmet merilne mize",
                },
                mobileDynoTabletDistance = {
                    description = "Največja razdalja v metrih od merilne mize za upravljanje s tablice in aktivne preizkuse.",
                    label = "Razdalja upravljanja s tablice",
                },
                nitroActivationKey = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Drži za nitro",
                },
                oilLeaksCooldownSeconds = {
                    description = "Sekunde do možnosti ponovnega puščanja zaradi trka.",
                    label = "Premor med trki",
                },
                oilLeaksEnabled = {
                    description = "Poškodovanim vozilom z motorjem z notranjim zgorevanjem dovoli puščanje tekočine med vožnjo.",
                    label = "Omogoči puščanje tekočin",
                },
                oilLeaksEngineOilChance = {
                    description = "Običajna verjetnost puščanja od 0 do 1.",
                    label = "Verjetnost puščanja motornega olja",
                },
                oilLeaksEngineOilCriticalChance = {
                    description = "Kritična verjetnost puščanja od 0 do 1.",
                    label = "Kritična verjetnost puščanja motornega olja",
                },
                oilLeaksEngineOilCriticalThreshold = {
                    description = "Stanje motornega olja, pri katerem ali pod katerim se uporabi kritična verjetnost.",
                    label = "Kritični prag motornega olja",
                },
                oilLeaksEngineOilThreshold = {
                    description = "Stanje motornega olja, pri katerem ali pod katerim se lahko začne puščanje.",
                    label = "Prag motornega olja",
                },
                oilLeaksForwardMotionRatio = {
                    description = "Zahtevani delež gibanja naprej od 0 do 1.",
                    label = "Delež gibanja naprej",
                },
                oilLeaksFrontalImpactEnabled = {
                    description = "Hudim čelnim trkom dovoli začasno puščanje motorne tekočine.",
                    label = "Puščanje pri čelnih trkih",
                },
                oilLeaksImpactChance = {
                    description = "Verjetnost od 0 do 1, da ustrezen trk sproži puščanje.",
                    label = "Verjetnost puščanja pri trku",
                },
                oilLeaksImpactRadius = {
                    description = "Polmer začetne točke razlite tekočine, nastale pri trku.",
                    label = "Polmer razlitja pri trku",
                },
                oilLeaksIntervalSeconds = {
                    description = "Najmanj sekund med točkami sledi.",
                    label = "Interval sledi",
                },
                oilLeaksLeakDurationSeconds = {
                    description = "Sekunde trajanja puščanja po ustreznem trku.",
                    label = "Trajanje puščanja pri trku",
                },
                oilLeaksMinBodyHealthLoss = {
                    description = "Najmanjša izguba stanja karoserije pri trku.",
                    label = "Najmanjša poškodba karoserije",
                },
                oilLeaksMinDistance = {
                    description = "Najmanjša prevožena razdalja med točkami sledi.",
                    label = "Razdalja sledi",
                },
                oilLeaksMinEngineHealthLoss = {
                    description = "Najmanjša izguba stanja motorja pri trku.",
                    label = "Najmanjša poškodba motorja",
                },
                oilLeaksMinFrontDeformation = {
                    description = "Zahtevana sprednja deformacija. Z 0 onemogoči to preverjanje.",
                    label = "Najmanjša sprednja deformacija",
                },
                oilLeaksMinImpactSpeedKmh = {
                    description = "Najnižja hitrost pred trkom v km/h.",
                    label = "Najnižja hitrost trka",
                },
                oilLeaksMinSpeedDropKmh = {
                    description = "Zahtevana izguba hitrosti v km/h med trkom.",
                    label = "Najmanjša izguba hitrosti",
                },
                oilLeaksMinSpeedKmh = {
                    description = "Najnižja hitrost vozila v km/h, pri kateri lahko puščanje tekočine ustvari sled.",
                    label = "Najnižja hitrost",
                },
                oilLeaksRadius = {
                    description = "Polmer običajnih točk sledi tekočine vozila.",
                    label = "Polmer sledi",
                },
                oilLeaksTransmissionFluidChance = {
                    description = "Običajna verjetnost puščanja od 0 do 1.",
                    label = "Verjetnost puščanja olja menjalnika",
                },
                oilLeaksTransmissionFluidCriticalChance = {
                    description = "Kritična verjetnost puščanja od 0 do 1.",
                    label = "Kritična verjetnost puščanja menjalnika",
                },
                oilLeaksTransmissionFluidCriticalThreshold = {
                    description = "Stanje olja menjalnika, pri katerem ali pod katerim se uporabi kritična verjetnost.",
                    label = "Kritični prag menjalnika",
                },
                oilLeaksTransmissionFluidThreshold = {
                    description = "Stanje olja menjalnika, pri katerem ali pod katerim se lahko začne puščanje.",
                    label = "Prag olja menjalnika",
                },
                orderInstallLiftBypassVehicleClasses = {
                    description = "Razredi vozil, ki lahko opravijo dela z naloga, odvisna od dvigala, brez delavniškega dvigala.",
                    itemLabel = "Dodaj razred vozila",
                    label = "Razredi vozil brez zahteve po dvigalu",
                    options = {
                        ["0"] = "Kompaktni avtomobili",
                        ["1"] = "Limuzine",
                        ["10"] = "Industrijska vozila",
                        ["11"] = "Delovna vozila",
                        ["12"] = "Kombiji",
                        ["13"] = "Kolesa",
                        ["14"] = "Čolni",
                        ["15"] = "Helikopterji",
                        ["16"] = "Letala",
                        ["17"] = "Vozila javnih služb",
                        ["18"] = "Intervencijska vozila",
                        ["19"] = "Vojaška vozila",
                        ["2"] = "SUV-ji",
                        ["20"] = "Gospodarska vozila",
                        ["21"] = "Vlaki",
                        ["22"] = "Vozila z odprtimi kolesi",
                        ["3"] = "Kupeji",
                        ["4"] = "Muscle avtomobili",
                        ["5"] = "Klasični športni avtomobili",
                        ["6"] = "Športni avtomobili",
                        ["7"] = "Superšportniki",
                        ["8"] = "Motocikli",
                        ["9"] = "Terensko",
                    },
                },
                orderInstallLiftBypassVehicleModels = {
                    description = "Imena modelov vozil, ki lahko opravijo dela z naloga, odvisna od dvigala, brez delavniškega dvigala.",
                    itemLabel = "Model vozila",
                    label = "Modeli vozil brez zahteve po dvigalu",
                },
                orderInstallNonMinigameDurationMs = {
                    description = "Milisekunde za korake vgradnje z naloga, ki ne uporabljajo miniigre.",
                    label = "Trajanje preproste vgradnje",
                },
                orderInstallNonMinigameVehicleClasses = {
                    description = "ID-ji razredov vozil, ki vedno uporabljajo običajno mehanično vgradnjo brez posebnih postopkov dvigala ali miniiger.",
                    label = "Razredi vozil brez miniiger",
                },
                orderInstallNonMinigameVehicleModels = {
                    description = "Imena modelov vozil, ki vedno uporabljajo običajno mehanično vgradnjo brez posebnih postopkov dvigala ali miniiger.",
                    label = "Modeli vozil brez miniiger",
                },
                partsDeliveryCompanyCard = {
                    description = "Za naročila dostave delov dovoli uporabo sredstev podjetja.",
                    label = "Plačilo s kartico podjetja",
                },
                partsDeliveryMode = {
                    description = "Ohrani običajni postopek fizične dostave ali celotno dostavo dodaj neposredno v inventar igralca, ki jo prevzame.",
                    label = "Obravnava dostave",
                    options = {
                        player_inventory = "Inventar igralca",
                        standard = "Običajni potek dostave",
                    },
                },
                partsDeliveryOpenDurationMs = {
                    description = "Milisekunde, potrebne za razpakiranje pripravljene dostave delov.",
                    label = "Trajanje odpiranja",
                },
                partsDeliveryOwnCash = {
                    description = "Zaposlenim dovoli plačilo zalog z gotovino.",
                    label = "Gotovina",
                },
                partsDeliveryOwnCard = {
                    description = "Igralcem dovoli plačilo naročil delov z lastnim denarjem.",
                    label = "Plačilo z osebno kartico",
                },
                partsDeliveryTimeSeconds = {
                    description = "Sekunde od naročila delov do pripravljene dostave.",
                    label = "Čas dostave",
                },
                partsTheftCatalyticConverterItem = {
                    description = "Predmet inventarja, prejet ob kraji katalizatorja.",
                    label = "Predmet katalizatorja",
                },
                partsTheftDealerAccount = {
                    description = "Račun za izplačila trgovca z ukradenimi deli, na primer money ali bank.",
                    label = "Račun izplačil trgovca",
                },
                partsTheftDealerItems = {
                    description = "Ukradeni predmeti, ki jih trgovec odkupuje, in njihovi zneski izplačila.",
                    itemLabel = "Predmet trgovca",
                    label = "Predmeti trgovca",
                },
                partsTheftDealerPayoutItem = {
                    description = "Predmet inventarja, prejet, ko je vrsta izplačila trgovca Predmet. Prodajna cena se uporabi kot količina predmeta.",
                    label = "Predmet izplačila trgovca",
                },
                partsTheftDealerPayoutType = {
                    description = "Izberi, ali trgovec plača na račun ogrodja ali izroči predmet inventarja.",
                    label = "Vrsta izplačila trgovca",
                    options = {
                        account = "Račun",
                        item = "Predmet",
                    },
                },
                partsTheftDealerSellDistance = {
                    description = "Največja razdalja do trgovca za prodajo ukradenih delov.",
                    label = "Razdalja prodaje trgovcu",
                },
                partsTheftDispatchCooldownSeconds = {
                    description = "Sekunde, preden lahko isti del vozila ustvari novo dispečersko obvestilo.",
                    label = "Premor med dispečerskimi obvestili",
                },
                partsTheftDispatchEnabled = {
                    description = "Ob kraji kolesa ali katalizatorja ustvari policijsko dispečersko obvestilo.",
                    label = "Pošlji policijsko obvestilo",
                },
                partsTheftDispatchJobs = {
                    description = "Imena poklicev, ki prejmejo obvestila o kraji delov.",
                    itemLabel = "Ime poklica",
                    label = "Poklici za dispečerska obvestila",
                },
                partsTheftDispatchMessage = {
                    description = "Sporočilo v dispečerskem opozorilu. Podpira {plate}, {part} in {type}.",
                    label = "Dispečersko sporočilo",
                },
                partsTheftDispatchTitle = {
                    description = "Naslov dispečerskega opozorila. Podpira {plate}, {part} in {type}.",
                    label = "Naslov dispečerskega obvestila",
                },
                partsTheftItem = {
                    description = "Predmet inventarja za krajo koles in katalizatorjev.",
                    label = "Predmet orodja za krajo",
                },
                partsTheftRemoveItemAfterUse = {
                    description = "Po uspešni kraji odstrani predmet orodja za krajo.",
                    label = "Porabi orodje za krajo",
                },
                partsTheftStolenWheelItem = {
                    description = "Predmet inventarja, prejet ob kraji koles.",
                    label = "Predmet ukradenega kolesa",
                },
                priceType = {
                    description = "Odstotek izračuna stroške iz cene vozila. Fiksno uporablja denarne zneske. Razred vozila uporablja tabelo cen po razredih.",
                    label = "Vrsta cene",
                    options = {
                        class = "Razred vozila",
                        fixed = "Fiksno",
                        percentage = "Odstotek",
                    },
                },
                publicUsersSeePrices = {
                    description = "Ko je omogočeno, javne stranke plačajo ob naročilu. Izklopi za ustvarjanje neplačanih nalogov za mehanično obračunavanje.",
                    label = "Zaračunaj javna samopostrežna naročila",
                },
                registryBikeChecks = {
                    description = "Kontrolne točke motociklov",
                    label = "Kontrolne točke motociklov",
                },
                registryCarChecks = {
                    description = "Kontrolne točke avtomobilov",
                    label = "Kontrolne točke avtomobilov",
                },
                registryDistance = {
                    description = "Servisna razdalja (metri)",
                    label = "Servisna razdalja (metri)",
                },
                registryKuvFee = {
                    description = "Pristojbina za tehnični pregled vozila",
                    label = "Pristojbina za tehnični pregled vozila",
                },
                registryKuvValidityDays = {
                    description = "Veljavnost novih pregledov v resničnem času. Privzeto: 30 dni. Obstoječi datumi poteka se ohranijo.",
                    label = "Veljavnost pregleda (resnični dnevi)",
                },
                registryKuvWarningDays = {
                    description = "Opozorilno obdobje (dni)",
                    label = "Opozorilno obdobje (dni)",
                },
                registryRegistrationFee = {
                    description = "Pristojbina za registracijo",
                    label = "Pristojbina za registracijo",
                },
                registryReinspectionFee = {
                    description = "Pristojbina za ponovni pregled",
                    label = "Pristojbina za ponovni pregled",
                },
                registryRequireKuv = {
                    description = "Za registracijo zahtevaj veljaven tehnični pregled vozila",
                    label = "Za registracijo zahtevaj veljaven tehnični pregled vozila",
                },
                registrySessionSeconds = {
                    description = "Rok za potrditev (sekunde)",
                    label = "Rok za potrditev (sekunde)",
                },
                registryTransferFee = {
                    description = "Pristojbina za prepis",
                    label = "Pristojbina za prepis",
                },
                registryVehicleTypes = {
                    description = "Dovoljene vrste vozil",
                    label = "Dovoljene vrste vozil",
                },
                subscriptionsAllowJobSubscriptions = {
                    description = "Pooblaščenim vodjem dovoli nakup naročnine za celoten poklic s sredstvi podjetja.",
                    label = "Naročnine podjetij",
                },
                subscriptionsCurrency = {
                    description = "Valuta sky_base za nakup naročnin, na primer bank.",
                    label = "Valuta plačila",
                },
                subscriptionsEnabled = {
                    description = "Omogoči naročnine delavnic, terminale za stranke in naročniške popuste.",
                    label = "Omogočeno",
                },
                subscriptionsMaximumDurations = {
                    description = "Največje število možnosti trajanja in cen na naročniški paket.",
                    label = "Največ trajanj",
                },
                subscriptionsMaximumModels = {
                    description = "Največje število naročniških paketov, ki jih lahko delavnica nastavi na tablici.",
                    label = "Največ paketov",
                },
                subscriptionsNpcEmoteClip = {
                    description = "Izbirni ponavljajoči se animacijski posnetek, uporabljen, ko je scenarij prazen.",
                    label = "Animacijski posnetek NPC",
                },
                subscriptionsNpcEmoteDict = {
                    description = "Izbirni animacijski slovar, uporabljen, ko je scenarij prazen.",
                    label = "Animacijski slovar NPC",
                },
                subscriptionsNpcPedModel = {
                    description = "Model lika na naročniških terminalih, na primer s_m_m_autoshop_01.",
                    label = "Model lika NPC",
                },
                subscriptionsNpcScenario = {
                    description = "Izbirni scenarij GTA, na primer WORLD_HUMAN_CLIPBOARD. Pusti prazno za uporabo animacije.",
                    label = "Scenarij NPC",
                },
                tuningBlockedPlates = {
                    description = "Vozil z eno od teh registrskih oznak ni mogoče predelati, jim vgrajevati ali odstranjevati predelav. Primerjava prezre velikost črk in presledke.",
                    itemLabel = "Registrska oznaka",
                    label = "Blokirane registrske oznake za predelave",
                },
                tuningFocusKey = {
                    description = "Privzeta tipka FiveM, npr. E, F6 ali MOUSE_BUTTON:MOUSE_RIGHT. Prazno pomeni brez privzete tipke. Igralci lahko tipke spremenijo v nastavitvah FiveM; shranjene nastavitve igralcev se ohranijo.",
                    label = "Interakcija z miško pri predelavah",
                },
                tuningWorkshopDistance = {
                    description = "Največja razdalja od točke samopostrežnih predelav za zahtevana dejanja vgradnje ali odstranitve.",
                    label = "Zahtevana razdalja do delavnice",
                },
                tuningWorkshopRequireForInstall = {
                    description = "Zahtevaj, da se vgradnje z nalogov za predelave začnejo in končajo blizu točke samopostrežnih predelav.",
                    label = "Zahtevaj delavnico za vgradnje",
                },
                tuningWorkshopRequireForRemoval = {
                    description = "Zahtevaj, da se odstranitve predelav začnejo in končajo blizu točke samopostrežnih predelav.",
                    label = "Zahtevaj delavnico za odstranitve",
                },
                vehicleCareRepairDurationMs = {
                    description = "Trajanje popravila v milisekundah.",
                    label = "Trajanje popravila",
                },
                vehicleCareRepairFixRealisticWheelDamage = {
                    description = "Pri dejanju popravila ponastavi tudi realistične poškodbe koles.",
                    label = "Popravi realistične poškodbe koles",
                },
                vehicleCareRepairItem = {
                    description = "Predmet inventarja za dejanje popravila vozila.",
                    label = "Predmet za popravilo",
                },
                vehicleCareRepairMaxDistance = {
                    description = "Največja razdalja do vozila med popravilom.",
                    label = "Največja razdalja popravila",
                },
                vehicleCareRepairRemoveAfterUse = {
                    description = "Po uporabi odstrani predmet za popravilo.",
                    label = "Porabi predmet za popravilo",
                },
                vehicleCareRepairVehicleDamage = {
                    description = "Pri dejanju popravila popravi običajne poškodbe vozila GTA.",
                    label = "Popravi poškodbe vozila",
                },
                vehicleCareRepairWearParts = {
                    description = "Izberi obrabne in servisne dele, ki jih obnovi predmet za popravilo. Tukaj izklopi tekočine, če morajo olje, hladilna tekočina, zavorna tekočina ali olje menjalnika zahtevati diagnostični postopek popravila.",
                    itemLabel = "Obrabni del",
                    label = "Deli, obnovljeni s kompletom za popravilo",
                },
                vehicleCareWashItem = {
                    description = "Predmet inventarja za pranje vozila.",
                    label = "Predmet za pranje",
                },
                vehicleCareWashRemoveAfterUse = {
                    description = "Po uporabi odstrani predmet za pranje.",
                    label = "Porabi predmet za pranje",
                },
                vehicleCareWaxCleanKilometers = {
                    description = "Razdalja, ki jo povoskano vozilo prevozi, preden se umaže.",
                    label = "Kilometri čistoče po voskanju",
                },
                vehicleCareWaxItem = {
                    description = "Predmet inventarja za voskanje vozila.",
                    label = "Predmet za voskanje",
                },
                vehicleCareWaxRemoveAfterUse = {
                    description = "Po uporabi odstrani predmet za voskanje.",
                    label = "Porabi predmet za voskanje",
                },
                vehicleClassPricing = {
                    description = "Preglasi vrsto cene in množitelj stroškov za vsak razred vozil GTA.",
                    label = "Cene po razredih vozil",
                },
                wearParts = {
                    description = "Obrabni deli vozila, njihova življenjska razdalja, zahtevani predmet za popravilo, poraba predmeta in potek vgradnje.",
                    fields = {
                        flow = {
                            options = {
                                catalytic_converter = "Katalizator",
                                fluid_refill = "Dolivanje tekočine",
                                hood_install = "Vgradnja pod pokrovom motorja",
                                oil_change = "Menjava olja",
                                performance = "Zmogljivost",
                                underbody_neon = "Podvozje / dvigalo",
                                wheel = "Kolo",
                            },
                        },
                    },
                    itemLabel = "Obrabni del",
                    label = "Obrabni deli",
                },
                wheelDamageDefaultMultiplier = {
                    description = "Osnovni množitelj poškodb koles.",
                    label = "Privzeti množitelj",
                },
                wheelDamageDeformationAngleThreshold = {
                    description = "Filtrira merilne točke deformacije, ki niso usmerjene nazaj proti karoseriji.",
                    label = "Prag kota merilne točke",
                },
                wheelDamageDeformationDamageIncrement = {
                    description = "Dodatna sila pri vsaki ponovitvi obnove.",
                    label = "Prirast deformacijskih poškodb",
                },
                wheelDamageDeformationEnabled = {
                    description = "Zajemi in obnovi udrtine karoserije med obnovami geometrije pri popravilu pnevmatik.",
                    label = "Obnovi deformacije",
                },
                wheelDamageDeformationInitialDamage = {
                    description = "Začetna sila pri obnavljanju udrtin.",
                    label = "Začetna deformacijska poškodba",
                },
                wheelDamageDeformationMaxIterations = {
                    description = "Največje število klicev SetVehicleDamage za ponovno oblikovanje udrtin.",
                    label = "Ponovitve deformacije",
                },
                wheelDamageDeformationThreshold = {
                    description = "Najmanjša zaznana velikost deformacije za shranjevanje.",
                    label = "Prag deformacije",
                },
                wheelDamageOffroadWheelsMultiplier = {
                    description = "Množitelj, uporabljen, ko ima vozilo terenska kolesa.",
                    label = "Množitelj terenskih koles",
                },
                wheelDamageRepairInstantDamageReapplyPasses = {
                    description = "Dodatne takojšnje ponovitve obnove poškodb zunaj koles po obnovi geometrije koles.",
                    label = "Ponovitve ponovne uveljavitve poškodb",
                },
                wheelDamageRepairInstantWheelStateReapplyPasses = {
                    description = "Dodatne takojšnje ponovitve za še manjkajoče ali predrte pnevmatike po popravilu kolesa.",
                    label = "Ponovitve ponovne uveljavitve stanja koles",
                },
                wheelDamageRepairPreserveNonWheelDamage = {
                    description = "Ohrani stanje karoserije, motorja, stekel, vrat, umazanijo in vidne poškodbe, ko popravilo pnevmatik obnovi geometrijo koles.",
                    label = "Ohrani poškodbe vozila",
                },
                wheelDamageRepairQuietWindowRemoval = {
                    description = "Kjer je mogoče, obnovi razbita stekla brez glasnega učinka razbitja.",
                    label = "Tiha obnova razbitih stekel",
                },
                wheelDamageRepairSilentPoppedReapply = {
                    description = "Znova uveljavi še predrte pnevmatike brez novega zvoka ali učinka poka.",
                    label = "Tiha ponovna uveljavitev predrtih pnevmatik",
                },
                wheelDamageTyreRepairAttachDistance = {
                    description = "Največja razdalja do poškodovane ali manjkajoče pnevmatike za dejanje namestitve.",
                    label = "Razdalja namestitve pnevmatike",
                },
                wheelDamageTyreRepairCarJackRemoveDistance = {
                    description = "Največja razdalja do postavljene dvigalke za dejanje odstranitve.",
                    label = "Razdalja odstranitve dvigalke",
                },
                wheelDamageVehicleClassMultipliers = {
                    description = "Množitelji poškodb po razredih vozil GTA.",
                    itemLabel = "Razred vozila",
                    label = "Množitelji razredov vozil",
                },
                vehicleCareRepairBlockForNonMechanicsWhenMechanicsOnDuty = {
                    label = "Blokiraj druge poklice, ko so mehaniki v službi",
                },
                allowsprint = {
                    label = "Dovoli sprint z dostavnimi škatlami",
                },
            },
            tuningCategories = {
                bodywork = "Karoserija in videz",
                electronics = "ECU in elektronika vozila",
                engineSounds = "Zvoki motorja",
                handling = "Vozne lastnosti",
                lights = "Luči",
                other = "Drugo",
                paint = "Lak",
                performance = "Zmogljivost",
                stance = "Drža vozila",
                wheels = "Kolesa",
            },
            tuningOptions = {
                antilag_enabled = {
                    label = "Anti-lag",
                    values = {
                        [0] = "Onemogočeno",
                        [1] = "Standard GTA",
                        [2] = "Cestno pokanje izpuha",
                        [3] = "Dirkalni anti-lag",
                        [4] = "Reli anti-lag",
                    },
                },
                electronic_automatic_hazards = {
                    label = "Samodejne varnostne utripalke",
                    values = {
                        [0] = "Izklopljeno",
                        [1] = "Vklopljeno",
                    },
                },
                electronic_brake_lights = {
                    label = "Zavorne luči",
                    values = {
                        [0] = "Običajno",
                        [1] = "Zasilno utripanje",
                        [2] = "Izklopljeno",
                    },
                },
                electronic_engine_tune = {
                    label = "Programska oprema motorja",
                    values = {
                        [0] = "Serijsko",
                        [1] = "Stopnja 1",
                        [2] = "Stopnja 2",
                        [3] = "Stopnja 3",
                        [4] = "Stopnja 4",
                    },
                },
                electronic_headlight_brightness = {
                    label = "Svetlost žarometov",
                    values = {
                        [0] = "25%",
                        [1] = "50%",
                        [2] = "75%",
                        [3] = "100%",
                        [4] = "125%",
                        [5] = "150%",
                    },
                },
                electronic_highbeams_on_horn = {
                    label = "Dolge luči ob trobljenju",
                    values = {
                        [0] = "Izklopljeno",
                        [1] = "Vklopljeno",
                    },
                },
                electronic_idle_rpm = {
                    label = "Vrtljaji prostega teka",
                    values = {
                        [0] = "Serijsko",
                        [1] = "20%",
                        [2] = "30%",
                        [3] = "40%",
                        [4] = "50%",
                    },
                },
                electronic_interior_light = {
                    label = "Notranja luč",
                    values = {
                        [0] = "Običajno",
                        [1] = "Rdeča",
                    },
                },
                electronic_mood_color = {
                    label = "Barva ambientalne osvetlitve",
                    values = {
                        [0] = "Izklopljeno",
                        [1] = "Rdeča",
                        [10] = "Limetna",
                        [11] = "Modrozelena",
                        [12] = "Indigo",
                        [13] = "Bela",
                        [14] = "Topla bela",
                        [15] = "Hladna bela",
                        [16] = "Jantarna",
                        [2] = "Modra",
                        [3] = "Zelena",
                        [4] = "Cian",
                        [5] = "Magenta",
                        [6] = "Rumena",
                        [7] = "Oranžna",
                        [8] = "Vijolična",
                        [9] = "Rožnata",
                    },
                },
                electronic_mood_intensity = {
                    label = "Jakost ambientalne osvetlitve",
                    values = {
                        [0] = "Pridušena",
                        [1] = "Običajno",
                        [2] = "Svetla",
                    },
                },
                electronic_radio_power = {
                    label = "Napajanje radia",
                    values = {
                        [0] = "Izklopljeno",
                        [1] = "Vklopljeno",
                    },
                },
                electronic_throttle_response = {
                    label = "Odziv plina",
                    values = {
                        [0] = "Več oprijema",
                        [1] = "Agresivno",
                    },
                },
                electronic_wheelie_tune = {
                    label = "Nastavitev za vožnjo po zadnjem kolesu",
                    values = {
                        [0] = "Izklopljeno",
                        [1] = "Mehko",
                        [2] = "Intenzivno",
                    },
                },
            },
            vehicleClassLabel = "Razred {id} ({name})",
        },
    },
}
