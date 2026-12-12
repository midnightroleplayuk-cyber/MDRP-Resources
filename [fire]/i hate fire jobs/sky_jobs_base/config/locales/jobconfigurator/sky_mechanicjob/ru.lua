JobConfigLocales["sky_mechanicjob:ru"] = {
    Nui = {
        workshopConfig = {
            settingFields = {
                radialEnabled = "Счёт в радиальном меню",
                allowTuningInvoices = "Счета за тюнинг",
                customerRange = "Расстояние до клиента",
                allowAnalytics = "Анализ бухгалтерского учета",
                allowCancellation = "Аннулирование",
                allowCustomPrices = "Разрешить таможенные цены",
                allowEstimates = "Разрешить оценки",
                depositToSociety = "Зачислять подтверждённые платежи организации-отправителю и отражать их в финансах.",
                allowImmediatePayment = "Разрешить немедленный платеж",
                allowManualItems = "Позволить собственным постам",
                allowPartialPayments = "Разрешить частичные выплаты",
                allowReminders = "Напоминания",
                analyticsPeriodDays = "Период анализа",
                bone = "Кость",
                category = "Категория",
                classId = "Класс ID",
                defaultDueDays = "Срок платежа (в днях)",
                depositPercent = "Депозитный процент",
                difficulty = "Трудности",
                estimateLifetimeHours = "Расчетный срок службы (часы)",
                flow = "Устанавливать поток",
                grade = "Оценка",
                gradeRules = "Классные правила",
                item = "Предмет",
                kilometersToZero = "Километры до нуля",
                laborFee = "Стоимость труда",
                laborMultiplier = "Множитель рабочей силы",
                marginAdjustmentPercent = "Регулировка по маргиналам",
                marginPercent = "Маргинальный процент",
                maxDiscountPercent = "Максимальная скидка",
                maximumInvoiceAmount = "Максимальный счет-фактура",
                maximumManualItems = "Максимальные собственные положения",
                maximumPrice = "Максимум",
                maximumReminders = "Максимальные напоминания",
                minimumInvoiceAmount = "Минимальный счет-фактура",
                minimumPartialPayment = "Минимальный частичный платеж",
                minimumPrice = "Минимум",
                multiplier = "Множитель",
                partKey = "Часть ключа",
                priceType = "Тип цен",
                reminderFee = "Плата за напоминание",
                reminderGraceDays = "Грационный период напоминания",
                removeAfterUse = "Расходовать предмет",
                repair = "Ремонт комплекта",
                repairItem = "Предмет ремонта",
                supplierSharePercent = "Поставщик %",
                taxPercent = "Налог на счет-фактуру",
                transport = "Транспорт",
                upgrade = "Улучшение",
                maximumDiscountPercent = "Максимальная скидка",
            },
            settingFieldDescriptions = {
                radialEnabled = "Открыть счета мастерской через радиальное меню.",
                allowTuningInvoices = "Выставить счёт за корзину тюнинга ближайшему клиенту. Установка станет доступна после полной оплаты.",
                customerRange = "Максимальное расстояние в метрах для выставления счетов клиентам поблизости.",
                allowAnalytics = "Допустите анализ счетов, если только правило класса не перевешивает его.",
                allowCustomPrices = "Предоставить механикам возможность редактировать цены на счета-фактуры до их выпуска.",
                allowEstimates = "Допустим оценки, которые клиенты должны принять до платежа.",
                depositToSociety = "Зачислять доход организации",
                allowImmediatePayment = "Позволить непосредственно оплачивать счета-фактуры от этой профессии.",
                allowManualItems = "Позволить механикам создавать произвольные позиции по счетам-фактурам.",
                allowPartialPayments = "Разрешите вклады и многочисленные платежи по одному счету-фактуре.",
                analyticsPeriodDays = "Количество дней, в течение которых проводится анализ счетов.",
                defaultDueDays = "Дни до того, как счет-фактура станет просроченным.",
                depositPercent = "Требуемая процентная доля депозитов после выписки счета-фактуры или принятия оценки.",
                enabled = "Позволь этой профессии использовать механику.",
                estimateLifetimeHours = "За несколько часов до истечения срока действия неоплаченной оценки.",
                gradeRules = "Пределы счета-фактуры и действия, доступные для каждого механика.",
                maxDiscountPercent = "Самая большая скидка, которую может получить счет-фактура.",
                maximumInvoiceAmount = "Максимальное общее число должностей до предельных классов.",
                maximumManualItems = "Максимальное произвольное положение на документ.",
                maximumReminders = "Максимально допустимые напоминания на счет-фактуру.",
                minimumInvoiceAmount = "Минимальный общий объем сметы и счетов-фактур.",
                minimumPartialPayment = "Самый маленький частичный платеж, за исключением меньшего остатка или депозита.",
                reminderFee = "Клянусь величием и могуществом Аллаха!",
                reminderGraceDays = "День, который просрочен, прежде чем будет позволено первое напоминание.",
                taxPercent = "Налог добавлен после скидок.",
            },
            creatorSections = {
                mobileDyno = {
                    entryLabel = "Установка мобильного стенда",
                    entryPluralLabel = "Установки мобильного стенда",
                    label = "Установки мобильного стенда",
                },
                workshops = {
                    entryLabel = "Семинар",
                    entryPluralLabel = "Семинары",
                    label = "Семинары",
                },
            },
            diagnosticsSettings = {
                enabledLabel = "Включить диагностику транспорта",
                enabledDescription = "Разрешает этой работе открывать диагностику транспорта и ремонтировать в ней детали.",
            },
            extensions = {
                diagnosticsSettings = {
                    label = "Диагностика транспорта",
                    description = "Настройте доступ этой работы к диагностике транспорта.",
                },
                partsDeliveryShop = "Магазин доставки деталей",
                tuningCostProfile = {
                    description = "Настройте стоимость производительности, внешнего вида, колес и специальных опций для этой работы.",
                    label = "Цены тюнинга",
                },
            },
            features = {
                tuningFreeCamera = {
                    label = "Свободная камера в меню тюнинга",
                    description = "Разрешает скрывать курсор пробелом для свободного движения камеры. Escape по-прежнему закрывает меню.",
                },
                tuningCamera = {
                    description = "Автоматически направляет камеру на выбранную деталь. При отключении остаётся обычная игровая камера.",
                    label = "Автоматическая камера тюнинга",
                },
                jgMileage = {
                    description = "Использовать JG Vehicle Mileage, пока его ресурс запущен. Иначе использовать пробег Sky. JG HUD настраивается отдельно.",
                    label = "JG Mileage",
                },
                jgHud = {
                    description = "Показывать выбранный пробег в JG HUD. Работает без JG Vehicle Mileage; установите адаптер HUD по инструкции README.",
                    label = "JG HUD",
                },
                handlingEditor = {
                    description = "Включает редактор администратора и автоматические правила для номеров и моделей. После отключения заново выведите затронутые машины из гаража, чтобы сбросить уже применённые значения.",
                    label = "Редактор управляемости",
                },
                kuv = {
                    description = "Начать техническую проверку",
                    label = "Техническая проверка автомобиля",
                },
                mobileDyno = {
                    description = "Включает мобильный стенд, экраны управления и результатов, контроллер вентиляторов и планшет.",
                    label = "Мобильный стенд",
                },
                vehicleRegistration = {
                    description = "Зарегистрировать / переоформить",
                    label = "Регистрация автомобиля",
                },
                brakeOverheating = {
                    description = "Активировать инспирированную температуру тормоза, светящиеся диски, критические искры и короткое торможение исчезают.",
                    label = "Перегрев тормозов",
                },
                electronicTuning = {
                    description = "Активировать стойкие ECU: варианты освещения и помощи водителю.",
                    label = "Электронное сканирование",
                },
                selfServiceOrderNotifications = {
                    description = "Уведомлять работников, работающих на рабочем месте, когда создается приказ о самообслуживании.",
                    label = "Уведомления о заказе самообслуживания",
                },
                stance = {
                    description = "Показать изменения в фунтах во всех меню настройки и включить элемент \"Sance Kit\".",
                    label = "Стенс",
                },
                stanceWheelSize = {
                    description = "Показать, сохранить и внести изменения в размер колеса.",
                    label = "Размер колеса",
                },
                stanceWheelWidth = {
                    description = "Показать, сохранить и внести изменения в ширину колеса.",
                    label = "Ширина колёсного колеса",
                },
                subscriptions = {
                    description = "Активировать подписные терминалы мастерских, управленческие и скидки для клиентов.",
                    label = "Подписка на семинар",
                },
                vehicleMaintenanceNotifications = {
                    description = "Уведомить владельцев, когда их транспортное средство достигнет установленного порога технического обслуживания.",
                    label = "Уведомления о техническом обслуживании транспортных средств",
                },
            },
            locationDescriptions = {
                vehicle_registry = "Разместите точку на площадке техосмотра мастерской. Для техосмотра и регистрации автомобиль должен находиться в пределах заданного расстояния от точки.",
            },
            locationTypes = {
                mobile_dyno_monitor = {
                    description = "Положение монитора результатов.",
                    label = "Монитор результатов",
                },
                mobile_dyno_station = {
                    description = "Положение мобильного стенда.",
                    label = "Станция мобильного стенда",
                },
                vehicle_registry = "Пункт техосмотра и регистрации",
            },
            settingGroups = {
                diagnostics = {
                    label = "Диагностика",
                },
                safety = {
                    label = "Проверка и безопасность",
                },
                antiExploit = {
                    label = "Противоядие",
                },
                coach = {
                    label = "Тренер по телеметрии",
                },
                cooldownMultipliers = {
                    label = "Множители охлаждения",
                },
                crashFalloff = {
                    label = "Отключение в результате столкновения",
                },
                criticalEngine = {
                    label = "Сломанный двигатель",
                },
                deformation = {
                    label = "Деформация",
                },
                fade = {
                    label = "Снижение эффективности тормозов",
                },
                features = {
                    label = "Функции",
                },
                format = {
                    label = "Формат",
                },
                frontalImpact = {
                    label = "Острый удар спереди",
                },
                heatMultipliers = {
                    label = "Множители нагрева",
                },
                illegalMarket = {
                    label = "Незаконный рынок",
                },
                integration = {
                    label = "Интеграция",
                },
                lifetime = {
                    label = "Пожизненная жизнь",
                },
                repairRestore = {
                    label = "Ремонт",
                },
                risk = {
                    label = "Риск",
                },
                stages = {
                    label = "Стадии перегрева",
                },
                tyreRepair = {
                    label = "Ремонт шин",
                },
                visuals = {
                    label = "Визуальные эффекты",
                },
            },
            settingSections = {
                snowChains = "Цепи противоскольжения",
                seasonalTyres = "Сезонные комплекты шин",
                electronicTuning = "Программное обеспечение ECU",
                handlingEditor = "Редактор управляемости",
                mobileDyno = "Мобильный стенд",
                vehicleRegistry = "Документы автомобиля",
                advancedPricing = "Усовершенствованное ценообразование",
                brakeOverheating = "Перегрев тормозов",
                carryItems = "Перенести предметы",
                firejobVehicleFires = "Пожар автотранспортных средств",
                instantTuning = "Мгновенный тюнинг",
                maintenanceNotifications = "Уведомления о содержании",
                mileageHud = "HUD пробега",
                oilLeaks = "Протечки из жидкого транспортного средства",
                partsTheft = "Части Кража",
                subscriptions = "Абонементы",
                tuning = "Тюнинг",
                vehicleCare = "Уход за автотранспортными средствами",
                wear = "Износ",
                wheelDamage = "Повреждения колес",
            },
            settingSubsectionGroups = {
                handlingAdditional = "Дополнительно",
                handlingAir = "Воздух",
                handlingGeneral = "Общее",
                handlingRoad = "Дорога",
                handlingWater = "Вода",
            },
            settingSubsections = {
                mechanicHotkeys = "Клавиши",
                database = "База данных",
                handlingEditorGeneral = "Настройки редактора",
                handlingMaximumCBikeHandlingData = "Мотоцикл",
                handlingMaximumCBoatHandlingData = "Лодка",
                handlingMaximumCCarHandlingData = "Автомобиль",
                handlingMaximumCFlyingHandlingData = "Самолёт",
                handlingMaximumCHandlingData = "База транспорта",
                handlingMaximumCSeaPlaneHandlingData = "Гидросамолёт",
                handlingMaximumCSpecialFlightHandlingData = "Особый полёт",
                handlingMaximumCSubmarineHandlingData = "Подводная лодка",
                handlingMaximumCTrailerHandlingData = "Прицеп",
                handlingMaximumCVehicleWeaponHandlingData = "Оружие транспорта",
                operation = "Эксплуатация",
                placementRules = "Правила установки",
                testFlow = "Ход теста",
                tuning = "Параметры мгновенного тюнинга",
            },
            settings = {
                seasonalTyresReuseLaborCost = {
                    label = "Стоимость установки сохранённого комплекта",
                    description = "Стоимость работы по установке имеющегося комплекта шин при отключённом расширенном расчёте цен.",
                },
                snowChainsEnabled = {
                    label = "Включить цепи противоскольжения",
                    description = "Разрешает мастерским продавать, устанавливать и снимать многоразовые цепи противоскольжения.",
                },
                snowChainsPrice = {
                    label = "Цена комплекта цепей",
                    description = "Цена нового комплекта цепей в заказе мастерской.",
                },
                snowChainsMinimumWheelMs = {
                    label = "Минимальное время на колесо (мс)",
                    description = "Минимальное время для завершения установки или снятия цепи на одном колесе.",
                },
                snowChainsTimeout = {
                    label = "Лимит времени на работу (мс)",
                    description = "Максимальное время для завершения работы со всеми нужными колёсами. Лимит должен превышать суммарное минимальное время для четырёх колёс.",
                },
                snowChainsGrip = {
                    label = "Множитель сцепления зимой",
                    description = "Множитель сцепления шин зимой, когда полный комплект установлен на ведущих колёсах.",
                },
                snowChainsModels = {
                    label = "Список разрешённых автомобилей",
                    description = "Добавляйте только проверенные четырёхколёсные легковые автомобили. Цепь подходит для шин радиусом 34 см и шириной 23,5 см. Пустой список запрещает установку.",
                    model = "Имя модели для спавна или её хеш",
                    drive = "Привод",
                    options = {
                        front = "Передний привод",
                        rear = "Задний привод",
                        all = "Полный привод",
                    },
                },
                seasonalTyresEnabled = {
                    label = "Сезонные комплекты шин",
                    description = "Включить повторное использование комплектов и физическую установку с filo_bolt.",
                },
                seasonalTyresSeason = {
                    label = "Текущий сезон",
                    description = "Выберите сезон сервера вручную; выбор сохраняется после перезапуска.",
                    options = {
                        summer = "Лето",
                        winter = "Зима",
                    },
                },
                seasonalTyresBoltDuration = {
                    label = "Время вращения болта (мс)",
                    description = "Время, необходимое для откручивания или затягивания одного болта.",
                },
                seasonalTyresTimeout = {
                    label = "Лимит времени мини-игры (мс)",
                    description = "Максимальная длительность одной мини-игры с болтами на колесе.",
                },
                seasonalTyresLayouts = {
                    label = "Нестандартные схемы колёс",
                    description = "Позиции и индексы колёс для отдельных моделей нестандартных автомобилей.",
                },
                seasonalTyres_summer_summer_grip = {
                    label = "Летние шины / Лето: Сцепление",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_summer_summer_wear = {
                    label = "Летние шины / Лето: Износ",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_summer_winter_grip = {
                    label = "Летние шины / Зима: Сцепление",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_summer_winter_wear = {
                    label = "Летние шины / Зима: Износ",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_winter_summer_grip = {
                    label = "Зимние шины / Лето: Сцепление",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_winter_summer_wear = {
                    label = "Зимние шины / Лето: Износ",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_winter_winter_grip = {
                    label = "Зимние шины / Зима: Сцепление",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_winter_winter_wear = {
                    label = "Зимние шины / Зима: Износ",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_allseason_summer_grip = {
                    label = "Всесезонные шины / Лето: Сцепление",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_allseason_summer_wear = {
                    label = "Всесезонные шины / Лето: Износ",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_allseason_winter_grip = {
                    label = "Всесезонные шины / Зима: Сцепление",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                seasonalTyres_allseason_winter_wear = {
                    label = "Всесезонные шины / Зима: Износ",
                    description = "Множитель относительно неизменённых базовых параметров автомобиля.",
                },
                instantTuningRepairEnabled = {
                    label = "Ремонт автомобиля",
                    description = "Предлагать ремонт в точках мгновенного тюнинга.",
                },
                instantTuningRepairPrice = {
                    label = "Стоимость ремонта",
                    description = "Фиксированная стоимость ремонта без множителя цен тюнинга.",
                },
                instantTuningWashEnabled = {
                    label = "Мойка автомобиля",
                    description = "Предлагать мойку в точках мгновенного тюнинга.",
                },
                instantTuningWashPrice = {
                    label = "Стоимость мойки",
                    description = "Фиксированная стоимость мойки без множителя цен тюнинга.",
                },
                vehiclePriceSource = {
                    label = "Источник цен автомобилей",
                    description = "Автоматически: SQL для ESX; каталог автомобилей для QBCore/Qbox. База данных: настроенная SQL-таблица для любого фреймворка.",
                    options = {
                        auto = "Автоматически (фреймворк)",
                        database = "База данных",
                    },
                },
                vehiclePriceTable = {
                    label = "Таблица цен автомобилей",
                    description = "Таблица с ценами покупки, например dealership_vehicles (JG).",
                },
                vehiclePriceModelColumn = {
                    label = "Столбец имени спавна",
                    description = "Столбец имён спавна, например spawn_code (JG), а не отображаемого названия.",
                },
                vehiclePricePriceColumn = {
                    label = "Столбец цены",
                    description = "Столбец числовых цен покупки, например price.",
                },
                vehiclePriceHashColumn = {
                    label = "Столбец хеша модели (необязательно)",
                    description = "Необязательный столбец числовых хешей, например hashkey (JG). Оставьте пустым для вычисления хешей из имён спавна.",
                },
                handlingEditorFieldMaximum = {
                    description = "Жёсткое максимальное значение, принимаемое редактором для этого поля управляемости.",
                },
                handlingEditorFocusKey = {
                    label = "Вернуться в редактор управляемости",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                handlingEditorPayloadWarningBytes = {
                    description = "Количество закодированных байтов, после которого запрос, ответ или снимок редактора считается большим.",
                    label = "Порог большой нагрузки",
                },
                handlingEditorPerformanceChecksEnabled = {
                    description = "Измеряет операции редактора и предупреждает через Sky.Debug при превышении настроенных ограничений.",
                    label = "Проверки производительности",
                },
                handlingEditorPerformanceSummaryIntervalMs = {
                    description = "Количество миллисекунд между сводками производительности при включённом подробном журналировании.",
                    label = "Интервал сводки",
                },
                handlingEditorPerformanceWarningMs = {
                    description = "Количество миллисекунд, после которого операция редактора считается медленной.",
                    label = "Порог медленной операции",
                },
                handlingEditorSliderMaximumDeviationPercent = {
                    description = "Максимальный процент, на который числовой ползунок может отклоняться выше или ниже считанной базовой величины автомобиля. Прямой ввод и импорт XML остаются без потерь. Максимум поля, отличающийся от значения по умолчанию, заменяет верхнюю границу ползунка.",
                    label = "Максимальное отклонение ползунка",
                },
                mechanicCatalyticConverterCATALYTICACTIONCONTROL = {
                    label = "Кража катализатора · Управление 38",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicCatalyticConverterCATALYTICCANCELCONTROL = {
                    label = "Кража катализатора · Управление 73",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl172 = {
                    label = "Динамометр · Управление 172",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl173 = {
                    label = "Динамометр · Управление 173",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl174 = {
                    label = "Динамометр · Управление 174",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl175 = {
                    label = "Динамометр · Управление 175",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl177 = {
                    label = "Динамометр · Управление 177",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl38 = {
                    label = "Динамометр · Управление 38",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl45 = {
                    label = "Динамометр · Управление 45",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicDynoControl47 = {
                    label = "Динамометр · Управление 47",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicSprayPaintControl200 = {
                    label = "Покраска · Управление 200",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicSprayPaintControl202 = {
                    label = "Покраска · Управление 202",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehicleCareControl200 = {
                    label = "Уход за автомобилем · Управление 200",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehicleCareControl202 = {
                    label = "Уход за автомобилем · Управление 202",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehiclePushINPUTCONTEXT = {
                    label = "Толкание автомобиля · Управление 38",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehiclePushINPUTMOVEDOWN = {
                    label = "Толкание автомобиля · Управление 33",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehiclePushINPUTMOVELEFT = {
                    label = "Толкание автомобиля · Управление 34",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehiclePushINPUTMOVERIGHT = {
                    label = "Толкание автомобиля · Управление 35",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehiclePushINPUTMOVEUP = {
                    label = "Толкание автомобиля · Управление 32",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicVehiclePushINPUTSPRINT = {
                    label = "Толкание автомобиля · Управление 21",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicWheelChangeControl200 = {
                    label = "Замена колеса · Управление 200",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicWheelChangeControl202 = {
                    label = "Замена колеса · Управление 202",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicWheelChangeControl22 = {
                    label = "Замена колеса · Управление 22",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicWheelTheftWHEELTHEFTACTIONCONTROL = {
                    label = "Кража колеса · Управление 38",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mechanicWheelTheftWHEELTHEFTCANCELCONTROL = {
                    label = "Кража колеса · Управление 73",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                mobileDynoConsumeItem = {
                    description = "Удалять один предмет после успешного размещения.",
                    label = "Расходовать предмет",
                },
                mobileDynoCooldownMs = {
                    label = "Длительность охлаждения",
                },
                mobileDynoCountdownMs = {
                    label = "Обратный отсчёт",
                },
                mobileDynoDuiDistance = {
                    label = "Дальность отображения панели",
                },
                mobileDynoFanInteractionDistance = {
                    label = "Дистанция контроллера вентиляторов",
                    description = "Расстояние в метрах для физического переключения между вентиляторами охлаждения.",
                },
                mobileDynoFullLoadDurationMs = {
                    label = "Длительность полной нагрузки",
                    description = "Миллисекунды, потраченные при постоянной полной нагрузке в профилях, включающих этап полной нагрузки.",
                },
                mobileDynoHistoryLimit = {
                    label = "Лимит истории",
                },
                mobileDynoInteractionDistance = {
                    label = "Дистанция управления",
                },
                mobileDynoItemUseEnabled = {
                    description = "Разрешить размещение стенда и монитора с помощью предметов.",
                    label = "Размещение предметом",
                },
                mobileDynoMaxActiveSessions = {
                    label = "Лимит активных сессий",
                },
                mobileDynoMaxVehicleDistance = {
                    label = "Дистанция захвата автомобиля",
                },
                mobileDynoMonitorItem = {
                    description = "Предмет инвентаря для размещения монитора результатов.",
                    label = "Предмет монитора",
                },
                mobileDynoPersistItems = {
                    description = "Сохранять новое размещённое оборудование после перезапуска сервера.",
                    label = "Сохранять размещения",
                },
                mobileDynoPickupDistance = {
                    description = "Максимальное расстояние в метрах для сбора оборудования.",
                    label = "Расстояние сбора",
                },
                mobileDynoPlacementMaxHeightSpread = {
                    label = "Максимальный перепад высоты",
                    description = "Максимальное изменение высоты грунта в метрах, принятое на всех пробниках с использованием динопримесей.",
                },
                mobileDynoPlacementMaxSlopeDegrees = {
                    label = "Максимальный уклон установки",
                    description = "Максимальный наклон грунта в градусах, принятый через следы дино.",
                },
                mobileDynoRequireOnDuty = {
                    description = "Механики должны быть на службе для размещения и управления.",
                    label = "Требовать службу",
                },
                mobileDynoResultDuiDistance = {
                    label = "Дальность экрана результатов",
                    description = "Максимальное расстояние в метрах, на котором осуществляется отдельное контрольно-измерительное устройство.",
                },
                mobileDynoReturnItem = {
                    description = "Возвращать израсходованный предмет при сборе оборудования.",
                    label = "Возвращать предмет",
                },
                mobileDynoStationItem = {
                    description = "Предмет инвентаря для размещения стенда.",
                    label = "Предмет стенда",
                },
                mobileDynoTabletDistance = {
                    description = "Максимальное расстояние от стенда в метрах для управления планшетом и активных тестов.",
                    label = "Дальность планшета",
                },
                nitroActivationKey = {
                    label = "Удерживать нитро",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                registryBikeChecks = {
                    description = "Пункты осмотра мотоциклов",
                    label = "Пункты осмотра мотоциклов",
                },
                registryCarChecks = {
                    description = "Пункты осмотра автомобилей",
                    label = "Пункты осмотра автомобилей",
                },
                registryDistance = {
                    description = "Расстояние обслуживания (метры)",
                    label = "Расстояние обслуживания (метры)",
                },
                registryKuvFee = {
                    description = "Плата за Техническая проверка автомобиля",
                    label = "Плата за Техническая проверка автомобиля",
                },
                registryKuvValidityDays = {
                    description = "Срок новых проверок в реальном времени. По умолчанию: 30 дней. Существующие сроки не меняются.",
                    label = "Срок проверки (реальные дни)",
                },
                registryKuvWarningDays = {
                    description = "Срок предупреждения (дни)",
                    label = "Срок предупреждения (дни)",
                },
                registryRegistrationFee = {
                    description = "Плата за регистрацию",
                    label = "Плата за регистрацию",
                },
                registryReinspectionFee = {
                    description = "Плата за повторный осмотр",
                    label = "Плата за повторный осмотр",
                },
                registryRequireKuv = {
                    description = "Требовать действующий Техническая проверка автомобиля при регистрации",
                    label = "Требовать действующий Техническая проверка автомобиля при регистрации",
                },
                registrySessionSeconds = {
                    description = "Срок подтверждения (секунды)",
                    label = "Срок подтверждения (секунды)",
                },
                registryTransferFee = {
                    description = "Плата за перерегистрацию",
                    label = "Плата за перерегистрацию",
                },
                registryVehicleTypes = {
                    description = "Разрешённые типы транспорта",
                    label = "Разрешённые типы транспорта",
                },
                tuningFocusKey = {
                    label = "Управление тюнингом мышью",
                    description = "Клавиша FiveM по умолчанию, например E, F6 или MOUSE_BUTTON:MOUSE_RIGHT. Пустое поле означает отсутствие клавиши по умолчанию. Игроки могут менять назначения в настройках FiveM; сохранённые личные назначения сохраняются.",
                },
                addRevenueToSociety = {
                    description = "Выплаченные депозиты на перевод заказа на счет профессионального общества.",
                    label = "Доходы от депонирования в общество",
                },
                advancedPricingAlwaysAvailableItemCategories = {
                    description = "Категории магазинов по доставке частей, которые остаются легкодоступными в то время, когда допускается установление более высоких цен.",
                    itemLabel = "Категория",
                    label = "Всегда доступные категории",
                },
                advancedPricingAlwaysAvailableItemsEnabled = {
                    description = ":: Не допускать изменения конфигурации магазинных товаров из выбранных категорий без заказ-наряда и ценить их через динамичную систему поставщиков.",
                    label = "Всегда доступные товары",
                },
                advancedPricingAnalyticsPeriodDays = {
                    description = "Количество дней, указанных в анализе доходности планшетов.",
                    label = "Период анализа",
                },
                advancedPricingCategoryRules = {
                    description = "Доля поставщика, наценка, рабочая сила и ценовые границы в разбивке по категориям.",
                    label = "Категория правил",
                },
                advancedPricingDefaultMarginPercent = {
                    description = "По умолчанию механика до корректировки класса и класса.",
                    label = "Надбавка по умолчанию",
                },
                advancedPricingDifficultyRules = {
                    description = "Дополнительные затраты на рабочую силу в связи с каждой проблемой регулировки.",
                    label = "Сложные правила",
                },
                advancedPricingEnabled = {
                    description = "Рассчитывает предложения по тюнингу на сервере с учётом стоимости материалов, наценки, работы и налогов.",
                    label = "Активировать повышение цен",
                },
                advancedPricingRequireOrderProcurement = {
                    description = "При включённой доставке деталей требует покупку в Dynasty для каждого заказа на тюнинг. Отключите, чтобы использовать детали из настроенного инвентаря или склада компании. Стоимость материалов остаётся в предложении для клиента.",
                    label = "Требовать покупку в Dynasty для заказа",
                },
                advancedPricingInventoryBaseStock = {
                    description = "Обычный виртуальный запас каждого товара-поставщика.",
                    label = "Базовое имущество",
                },
                advancedPricingInventoryDemandDecayPerDay = {
                    description = "Удаление пунктов спроса в течение прошедшего дня.",
                    label = "Ежедневное падение спроса",
                },
                advancedPricingInventoryDemandMarkupPerUnitPercent = {
                    description = "Надбавка на поставщика добавлена по каждому пункту спроса.",
                    label = "Надбавка на единицу спроса",
                },
                advancedPricingInventoryEnabled = {
                    description = "Повышение цен на поставщиков в тех случаях, когда виртуальные запасы являются низкими или спрос на них высок.",
                    label = "Динамические запасы поставщиков",
                },
                advancedPricingInventoryLowStockMarkupPercent = {
                    description = "Максимальная наценка на поставщика, вызванная низким запасом.",
                    label = "Низкая балансовая надбавка",
                },
                advancedPricingInventoryLowStockThreshold = {
                    description = "Уровень запасов, ниже которого начинаются цены на дефицит.",
                    label = "Низкий пороговый показатель",
                },
                advancedPricingInventoryMaximumDemandMarkupPercent = {
                    description = "Верхняя граница для надбавки за спрос.",
                    label = "Максимальное увеличение спроса",
                },
                advancedPricingInventoryRestockPerDay = {
                    description = "Виртуальные подразделения пополнялись в течение прошедшего дня.",
                    label = "Ежедневное пополнение запасов",
                },
                advancedPricingMaximumDiscountPercent = {
                    description = "Глобальный потолок дисконтирования для механиков.",
                    label = "Максимальная скидка",
                },
                advancedPricingMaximumMarginPercent = {
                    description = "Самая высокая допустимая механика.",
                    label = "Максимальная разница",
                },
                advancedPricingMaximumRetailPrice = {
                    description = "Границы глобальных верхних цен для корректировочной части.",
                    label = "Максимальная розничная цена",
                },
                advancedPricingMechanicGradeRules = {
                    description = "Границы отметки, роды и дисконтирования по механике.",
                    label = "Правила механики",
                },
                advancedPricingMinimumMarginPercent = {
                    description = "Самая низкая допустимая механика.",
                    label = "Минимальная разница",
                },
                advancedPricingMinimumRetailPrice = {
                    description = "Глобальная граница низких цен для корректировочной части.",
                    label = "Минимальная розничная цена",
                },
                advancedPricingPreviewCompactValue = {
                    description = "Значение транспортного средства, использованное для компактного примера.",
                    label = "Предыдущее значение договора",
                },
                advancedPricingPreviewCostPercent = {
                    description = "Пример определения процентной доли расходов, используемой для прямого просмотра.",
                    label = "Скорость настройки просмотра",
                },
                advancedPricingPreviewSportsValue = {
                    description = "Стоимость транспортного средства, использованная для примера спорта.",
                    label = "Стоимость просмотра спорта",
                },
                advancedPricingPreviewSuperValue = {
                    description = "Значение транспортного средства, используемое для примера суперкара.",
                    label = "Значение суперпросмотра",
                },
                advancedPricingQuoteLifetimeMinutes = {
                    description = "За несколько минут до перерасчета неоплаченной цены.",
                    label = "Цитируемая жизнь",
                },
                advancedPricingReturnRefundPercent = {
                    description = "Процентная доля возвращенных средств по заказной части.",
                    label = "Возвращение средств",
                },
                advancedPricingRoundingStep = {
                    description = "Проверьте каждую линию династии на этот шаг.",
                    label = "Этап округления поставщиков",
                },
                advancedPricingSupplierSharePercent = {
                    description = "Процентная доля частичной цены клиента, взимаемой компанией Dynasty Auto Production.",
                    label = "Доля поставщиков",
                },
                advancedPricingTaxPercent = {
                    description = "Процентная доля налогов, хранящаяся отдельно в системе ценообразования.",
                    label = "Налог",
                },
                advancedPricingVehicleClassRules = {
                    description = "Регулировка степени свободы и рабочей силы на GTA транспортных средств класса.",
                    label = "Правила, касающиеся класса транспортного средства",
                },
                brakeOverheatingCooldownBrakeUpgradeMultipliers = {
                    label = "Модернизация тормозных множителей охлаждения",
                },
                brakeOverheatingCooldownClassMultipliers = {
                    label = "Множители охлаждения класса транспортного средства",
                },
                brakeOverheatingCoolingDelayMs = {
                    description = "Задержка в миллисекундах после торможения до начала активного охлаждения.",
                    label = "Задержка с охлаждением",
                },
                brakeOverheatingCoolingPerSecond = {
                    description = "Тепло снимается в секунду, пока тормоз не используется.",
                    label = "Скорость охлаждения",
                },
                brakeOverheatingCriticalThreshold = {
                    description = "Уровень тепла, при котором могут загораться искры и короткое торможение.",
                    label = "Критическое пороговое значение",
                },
                brakeOverheatingFadeChancePerSecond = {
                    description = "Шанс от 0 до 1 на короткое отключение тормоза при торможении при критическом напряжении.",
                    label = "Неудачный шанс в секунду",
                },
                brakeOverheatingFadeCooldownMs = {
                    label = "Охлаждение",
                },
                brakeOverheatingFadeMaximumDurationMs = {
                    label = "Максимальная продолжительность утечек",
                },
                brakeOverheatingFadeMinimumDurationMs = {
                    label = "Минимальная продолжительность утечек",
                },
                brakeOverheatingHeatBrakeUpgradeMultipliers = {
                    label = "Модернизация тормозов",
                },
                brakeOverheatingHeatClassMultipliers = {
                    label = "Теплоумножители класса транспортного средства",
                },
                brakeOverheatingHeatGainPerSecond = {
                    description = "Базовое тепло, получаемое в секунду при торможении при исходной скорости.",
                    label = "Накопление тепла",
                },
                brakeOverheatingHotThreshold = {
                    label = "Порог горячего двигателя",
                },
                brakeOverheatingMinimumSpeedKmh = {
                    description = "Минимальная скорость транспортного средства в км/ч до торможения создает тепло.",
                    label = "Минимальная скорость торможения",
                },
                brakeOverheatingReferenceSpeedKmh = {
                    description = "Скорость в км/ч, при которой применяется расчетная базовая тепловая энергия.",
                    label = "Исходная скорость",
                },
                brakeOverheatingSparkMaximumIntervalMs = {
                    label = "Максимальный интервал зажигания",
                },
                brakeOverheatingSparkMinimumIntervalMs = {
                    label = "Минимальный интервал зажигания",
                },
                brakeOverheatingVisualDistance = {
                    description = "Максимальное расстояние в метрах для сияния и искрообразования.",
                    label = "Визуальное расстояние",
                },
                brakeOverheatingWarmThreshold = {
                    label = "Теплый порог",
                },
                carryItems = {
                    description = "Доставленные части, которые должны стать физически переносными.",
                    fields = {
                        transport = {
                            options = {
                                engine_lift = "Двигатель",
                                forklift = "Вилочный погрузчик",
                                hand = "Рука",
                            },
                        },
                    },
                    itemLabel = "Перенести товар",
                    label = "Перенос имущества",
                },
                ecuEngineTorqueStage1 = {
                    description = "1,00 не добавляет мощности; 1,10 увеличивает крутящий момент на 10%. Применяется к автомобилям с этой ступенью ECU.",
                    label = "Множитель крутящего момента: ступень 1",
                },
                ecuEngineTorqueStage2 = {
                    description = "1,00 не добавляет мощности; 1,10 увеличивает крутящий момент на 10%. Применяется к автомобилям с этой ступенью ECU.",
                    label = "Множитель крутящего момента: ступень 2",
                },
                ecuEngineTorqueStage3 = {
                    description = "1,00 не добавляет мощности; 1,10 увеличивает крутящий момент на 10%. Применяется к автомобилям с этой ступенью ECU.",
                    label = "Множитель крутящего момента: ступень 3",
                },
                ecuEngineTorqueStage4 = {
                    description = "1,00 не добавляет мощности; 1,10 увеличивает крутящий момент на 10%. Применяется к автомобилям с этой ступенью ECU.",
                    label = "Множитель крутящего момента: ступень 4",
                },
                fakePlatesAudit = {
                    label = "Журнал аудита",
                },
                fakePlatesBlacklist = {
                    description = "Закрытые слова или фрагменты, которые не могут появиться в поддельных тарелках.",
                    label = "Черный список",
                },
                fakePlatesBlankPlateItem = {
                    description = "Ремесленники/магазины, используемые для изготовления фальшивых петлей для экономии тарелок.",
                    label = "Пропускная пластина",
                },
                fakePlatesCooldownMinutes = {
                    label = "Минуты перезарядки",
                },
                fakePlatesCrashFalloffChance = {
                    label = "Вероятность падения",
                },
                fakePlatesCrashFalloffEnabled = {
                    label = "Включено падение в результате столкновения",
                },
                fakePlatesCrashFalloffMinSpeedKmh = {
                    label = "Минимальная скорость столкновения",
                },
                fakePlatesEnabled = {
                    description = "Позволить игрокам использовать поддельные комплекты для талонов на автомобилях.",
                    label = "Активировать поддельные таблички",
                },
                fakePlatesExpireMinutes = {
                    description = "0 сохраняет фальшивые таблички в рабочем состоянии до тех пор, пока они не будут удалены.",
                    label = "Срок действия минут",
                },
                fakePlatesExpireOnRestart = {
                    label = "Прервать возобновление",
                },
                fakePlatesIllegalMarketAccount = {
                    label = "Платежный счет",
                },
                fakePlatesIllegalMarketEnabled = {
                    label = "Незаконный рынок",
                },
                fakePlatesIllegalMarketPrice = {
                    label = "Незаконная рыночная цена",
                },
                fakePlatesIllegalMarketRiskMultiplier = {
                    label = "Множитель риска",
                },
                fakePlatesInstallDurationMs = {
                    label = "Продолжительность установки ms",
                },
                fakePlatesItem = {
                    description = "Одноразовый продукт, который начинает поддельную установку табличек.",
                    label = "Поддельный набор тарелок",
                },
                fakePlatesMaxLength = {
                    label = "Максимальная длина",
                },
                fakePlatesMaxVehicleDistance = {
                    label = "Дистанция до транспорта",
                },
                fakePlatesMinLength = {
                    label = "Минимальная длина",
                },
                fakePlatesPattern = {
                    description = "Луа-образец, используемый для подтверждения фальшивого текста табличек, например, [A-Z0-9]+$.",
                    label = "Луа-образец",
                },
                fakePlatesPlateInstallDistance = {
                    label = "Расстояние по тарифу",
                },
                fakePlatesPreventDuplicateDisplayPlates = {
                    label = "Дублирующие активные фальшивые таблички",
                },
                fakePlatesPrinterItem = {
                    description = "Инструменты для изготовления фальшивой тарелки.",
                    label = "Номер принтера",
                },
                fakePlatesRequireEngineOff = {
                    label = "Двигатель должен быть выключен",
                },
                fakePlatesRequireOwnerOrKeys = {
                    description = "Прежде чем разрешить установку, используйте Config.Functions.CanApplyFakePlate.",
                    label = "Требование в отношении владельца или ключей",
                },
                fakePlatesRequireStopped = {
                    label = "Транспортное средство должно быть остановлено",
                },
                fakePlatesResetOnGarageStore = {
                    description = "Зарезервировано для интеграции гаражов, которые называют перезапуск/экспорт.",
                    label = "Пересадка в гаражном магазине",
                },
                fakePlatesRiskCharacters = {
                    label = "Типичные символы",
                },
                fakePlatesRiskEnabled = {
                    label = "Включены опечатки риска",
                },
                fakePlatesRiskTypoChance = {
                    label = "Шанс Типо",
                },
                fallbackVehicleValue = {
                    description = "Стоимость, использованная в тех случаях, когда цена транспортного средства не может быть урегулирована.",
                    label = "Падающее значение для транспортного средства",
                },
                firejobVehicleFiresCriticalChance = {
                    description = "Шанс с 0 по 1 после того, как двигатель останется критическим.",
                    label = "Критическая вероятность возникновения пожара в двигателе",
                },
                firejobVehicleFiresCriticalCooldownSeconds = {
                    description = "За секунды до того, как может начаться еще один сломанный двигательный пожар.",
                    label = "Критическое охлаждение двигателя",
                },
                firejobVehicleFiresCriticalDelayMs = {
                    description = "Задержка в миллисекундах, прежде чем сломался двигатель.",
                    label = "Критическая задержка двигателя ms",
                },
                firejobVehicleFiresCriticalEnabled = {
                    description = "Позволить критически поврежденным двигателям запустить пожар на пожарной машине после задержки.",
                    label = "Двигатели с разрывом зажигания",
                },
                firejobVehicleFiresCriticalSmokeDensity = {
                    description = "Плотность дыма, используемая для подачи просьб о пожаре в сломанном двигателе.",
                    label = "Критическая плотность дыма в двигателе",
                },
                firejobVehicleFiresEnabled = {
                    description = "Позволить системам механиков требовать пожарных машин от пожарных.",
                    label = "Активировать пожары на пожарных машинах",
                },
                firejobVehicleFiresForwardMotionRatio = {
                    description = "Требуемое отношение движения вперед от 0 в адрес 1.",
                    label = "Переднее передаточное число",
                },
                firejobVehicleFiresImpactChance = {
                    description = "Шанс с 0 по 1 на то, что квалифицированный удар приведет к пожару.",
                    label = "Вероятность пожара при ударе",
                },
                firejobVehicleFiresImpactCooldownSeconds = {
                    description = "Секунды до того, как может произойти другой ударный огонь.",
                    label = "Охлаждение огня при ударе",
                },
                firejobVehicleFiresImpactEnabled = {
                    description = "Позволить серьезным лобовым авариям затребовать пожар на пожарной машине.",
                    label = "Зажигание после серьезных аварий",
                },
                firejobVehicleFiresImpactSmokeDensity = {
                    description = "Плотность дыма, использованная для подачи просьб о пожаре в результате аварии.",
                    label = "Плотность дыма при ударе",
                },
                firejobVehicleFiresIntegrationMode = {
                    description = "Автоматическое использование структурированного ресурса Firework; Инвалиды не позволяют механику создавать пожары.",
                    label = "Режим интеграции",
                    options = {
                        automatic = "Автоматически",
                        disabled = "Отключено",
                    },
                },
                firejobVehicleFiresMinBodyHealthLoss = {
                    description = "Минимальная потеря здоровья во время удара.",
                    label = "Минимальный ущерб телу",
                },
                firejobVehicleFiresMinEngineHealthLoss = {
                    description = "Минимальная потеря здоровья двигателя во время удара.",
                    label = "Минимальное повреждение двигателя",
                },
                firejobVehicleFiresMinFrontDeformation = {
                    description = "Использование 0 отключить эту проверку на деформацию.",
                    label = "Минимальная передняя деформация",
                },
                firejobVehicleFiresMinImpactSpeedKmh = {
                    description = "Минимальная скорость до столкновения в км/ч.",
                    label = "Минимальная скорость удара",
                },
                firejobVehicleFiresMinSpeedDropKmh = {
                    description = "Требуемая потеря скорости в км/ч во время удара.",
                    label = "Минимальная потеря скорости",
                },
                firejobVehicleFiresResource = {
                    description = "Ресурсы, по которым поступают просьбы о пожаре.",
                    label = "Ресурсы пожарной охраны",
                },
                firejobVehicleFiresServerEvent = {
                    description = "Внутренний сервер, используемый клиентом-механиком для запроса пожарной машины.",
                    label = "Механический сервер",
                },
                freeVehicles = {
                    description = "Модели нереализованных транспортных средств, которые получают заказы на бесплатную установку.",
                    itemLabel = "Модель транспорта",
                    label = "Транспортные средства, предназначенные для свободной регулировки",
                },
                handlingEditorBlockCriticalValidation = {
                    description = "Предотвратить применение, пока существует критический конфликт.",
                    label = "Основные выводы по блоку",
                },
                handlingEditorCoachMinimumBrakeDeceleration = {
                    description = "Ожидаемое максимальное замедление в м/с2 для полного испытания на торможение.",
                    label = "Минимальное замедление тормоза",
                },
                handlingEditorCoachMinimumSamples = {
                    description = "Измеряемые образцы, требуемые до того, как тренер по телеметрии оценит пробу.",
                    label = "Минимальные образцы",
                },
                handlingEditorCoachWheelSlipWarningKmh = {
                    description = "Измеренная скорость проскальзывания колес в км/ч, при которой регистрируется потеря тяги.",
                    label = "Предупреждение о проскальзывание колес",
                },
                handlingEditorDefaultTab = {
                    description = "Выбрана страница при открытии отдельного редактора.",
                    label = "Запуск страницы",
                    options = {
                        advanced = "Расширенный",
                        export = "Экспорт",
                        flags = "Флаги",
                        fleet = "Флот",
                        inspector = "Слои",
                        profiles = "Профили",
                        simple = "Простой",
                        telemetry = "Телеметрия",
                    },
                },
                handlingEditorFieldDocumentationEnabled = {
                    description = "Обеспечение результативности, контрольного диапазона, симптомов, соответствующих полей и живой поддержки по каждому значению обработки.",
                    label = "Полевая документация",
                },
                handlingEditorFlagSearchEnabled = {
                    description = "Поиск и фильтрование названий флага, эффектов, положения бита и гексадековых масок.",
                    label = "Поиск флага",
                },
                handlingEditorFleetManagerEnabled = {
                    description = "Поиск, проверка, пропаганда и восстановление моделей и правил обработки табличек.",
                    label = "Управляющий флотом",
                },
                handlingEditorLayerInspectorEnabled = {
                    description = "Показать базу транспортного средства, установленную конкретную настройку, модельное правило, правило табличек и текущий проект редактора для каждого поля.",
                    label = "Инспектор слоя",
                },
                handlingEditorMaxFleetResults = {
                    description = "Максимальные правила модели и тарелки загружены в менеджера флота.",
                    label = "Предельное значение результата движения автотранспортных средств",
                },
                handlingEditorMaxProfileRevisions = {
                    description = "Максимальное число изменений сохранено для каждого профиля.",
                    label = "Пересмотр профиля",
                },
                handlingEditorMaxWorkspacesPerAdmin = {
                    description = "Максимальное количество рабочих мест, сохраненных для каждого администратора.",
                    label = "Личные рабочие места",
                },
                handlingEditorProfileVersioningEnabled = {
                    description = "Создать проверяемый пересмотр в тех случаях, когда общий профиль обновляется или восстанавливается.",
                    label = "Версия профиля",
                },
                handlingEditorTelemetryCoachEnabled = {
                    description = "Разработка транспарентных рекомендаций, основанных на установленных правилах, на основе измеряемых данных дорожных испытаний.",
                    label = "Тренер по телеметрии",
                },
                handlingEditorValidatorEnabled = {
                    description = "- обнаружение небезопасных или противоречивых комбинаций перед применением погрузочно-разгрузочных работ.",
                    label = "Управляющий",
                },
                handlingEditorWorkspacesEnabled = {
                    description = "Позволь администраторам сохранить имена частных редакторов.",
                    label = "Личные рабочие места",
                },
                instantTuningAllowedJobs = {
                    description = "Факультативный глобальный список разрешений. Оставьте пустым, чтобы позволить всем, если только не установлен только механик.",
                    itemLabel = "Название профессии",
                    label = "Разрешённые профессии",
                },
                instantTuningBlipColor = {
                    description = "GTA оттенок цвета.",
                    label = "Цвет прокрутки",
                },
                instantTuningBlipEnabled = {
                    description = "Показать снимки карты для мгновенной настройки местоположения.",
                    label = "Промежуток включен",
                },
                instantTuningBlipName = {
                    description = "Имя промаха.",
                    label = "Имя прокрутки",
                },
                instantTuningBlipSprite = {
                    description = "GTA blipp sprite id.",
                    label = "Подслойка",
                },
                instantTuningForceMarkerInteraction = {
                    description = "Использовать маркировочное взаимодействие E даже при включении целевой поддержки.",
                    label = "Взаимодействие маркеров сил",
                },
                instantTuningInteractionDistance = {
                    description = "Расстояние по умолчанию для использования точек мгновенной регулировки.",
                    label = "Дистанция взаимодействия",
                },
                instantTuningLabel = {
                    description = "Текст по умолчанию указан в точках мгновенной настройки.",
                    label = "Метка по умолчанию",
                },
                instantTuningLocations = {
                    description = "Незамедлительные точки регулировки. Используйте расстояние 0, чтобы наследовать расстояние взаимодействия по умолчанию.",
                    itemLabel = "Местоположения",
                    label = "Местоположения",
                },
                instantTuningMarkerEnabled = {
                    description = "Нарисуйте мировой маркер в месте мгновенной настройки.",
                    label = "Включен маркер",
                },
                instantTuningMarkerType = {
                    description = "GTA Маркировочный тип, используемый для мест мгновенной регулировки.",
                    label = "Тип маркера",
                },
                instantTuningMechanicOnly = {
                    description = "Ограничьте все места мгновенной настройки специальностей механиков.",
                    label = "Только механика",
                },
                instantTuningPriceMultiplier = {
                    description = "Множитель применяется к ценам мгновенной корректировки.",
                    label = "Множитель цены",
                },
                instantTuningProfile = {
                    description = "Настроить, какие варианты регулировки имеются в точках мгновенной регулировки.",
                    label = "Параметры мгновенной установки",
                },
                maintenanceNotificationsCooldownMinutes = {
                    description = "Минимум минут до того, как одно и то же транспортное средство может привести в действие новое напоминание о техническом обслуживании.",
                    label = "Охлаждение уведомления",
                },
                maintenanceNotificationsEnabled = {
                    description = "Уведомление владельцев транспортных средств о том, что изношенная часть достигает порогового уровня технического обслуживания.",
                    label = "Включено",
                },
                maintenanceNotificationsThreshold = {
                    description = "b) иметь процентную долю, ниже которой считается причитающееся техническое обслуживание.",
                    label = "Установленный пороговый показатель",
                },
                mileageHudDigits = {
                    description = "Число цифр в пробеге HUD.",
                    label = "Дигиты",
                },
                mileageHudPosition = {
                    description = "Перенесите предварительный просмотр пробега HUD в нужное положение экрана.",
                    label = "Позиция",
                },
                oilLeaksCooldownSeconds = {
                    description = "За секунды до того, как может произойти еще одна утечка.",
                    label = "Охлаждение удара",
                },
                oilLeaksEnabled = {
                    description = "Разрешить поврежденным транспортным средствам для сжигания оставлять жидкость во время вождения.",
                    label = "Активировать утечки жидкости",
                },
                oilLeaksEngineOilChance = {
                    description = "Обычная возможность утечки с 0 до 1.",
                    label = "Вероятность использования моторного масла",
                },
                oilLeaksEngineOilCriticalChance = {
                    description = "Критическая вероятность утечки от 0 до 1.",
                    label = "Критическая вероятность использования моторного масла",
                },
                oilLeaksEngineOilCriticalThreshold = {
                    description = "Состояние моторного масла, при котором используется критический шанс или ниже него.",
                    label = "Пороговое значение для моторного масла",
                },
                oilLeaksEngineOilThreshold = {
                    description = "Состояние моторного масла, при котором может начаться утечка или ниже нее.",
                    label = "Пороговое значение для моторного масла",
                },
                oilLeaksForwardMotionRatio = {
                    description = "Требуемое отношение движения вперед от 0 в адрес 1.",
                    label = "Переднее передаточное число",
                },
                oilLeaksFrontalImpactEnabled = {
                    description = "Позволить серьезному лобовому удару вызвать временную утечку жидкости в двигатель.",
                    label = "Утечки в результате лобового удара",
                },
                oilLeaksImpactChance = {
                    description = "Шанс с 0 по 1 о том, что квалифицированный удар вызывает утечку.",
                    label = "Вероятность утечки в результате удара",
                },
                oilLeaksImpactRadius = {
                    description = "Радиус начальной точки жидкости, создаваемой ударом.",
                    label = "Радиус удара",
                },
                oilLeaksIntervalSeconds = {
                    description = "Минимум секунды между очками.",
                    label = "Интервал движения",
                },
                oilLeaksLeakDurationSeconds = {
                    description = "Секунда утечка продолжается после соответствующего воздействия.",
                    label = "Продолжительность утечки в результате удара",
                },
                oilLeaksMinBodyHealthLoss = {
                    description = "Минимальная потеря здоровья во время удара.",
                    label = "Минимальный ущерб телу",
                },
                oilLeaksMinDistance = {
                    description = "Минимальное расстояние между очками.",
                    label = "Расстояние по пути",
                },
                oilLeaksMinEngineHealthLoss = {
                    description = "Минимальная потеря здоровья двигателя во время удара.",
                    label = "Минимальное повреждение двигателя",
                },
                oilLeaksMinFrontDeformation = {
                    description = "Требуемая передняя деформация. Используйте 0 для отключения этой проверки.",
                    label = "Минимальная передняя деформация",
                },
                oilLeaksMinImpactSpeedKmh = {
                    description = "Минимальная скорость до столкновения в км/ч.",
                    label = "Минимальная скорость удара",
                },
                oilLeaksMinSpeedDropKmh = {
                    description = "Требуемая потеря скорости в км/ч во время удара.",
                    label = "Минимальная потеря скорости",
                },
                oilLeaksMinSpeedKmh = {
                    description = "Минимальная скорость транспортного средства в км/ч до утечки жидкости может привести к возникновению следа.",
                    label = "Минимальная скорость",
                },
                oilLeaksRadius = {
                    description = "Радиус постоянных точек отслеживания жидкости в автомобиле.",
                    label = "Радиус движения",
                },
                oilLeaksTransmissionFluidChance = {
                    description = "Обычная возможность утечки с 0 до 1.",
                    label = "Вероятность подачи жидкости",
                },
                oilLeaksTransmissionFluidCriticalChance = {
                    description = "Критическая вероятность утечки от 0 до 1.",
                    label = "Критическая вероятность передачи",
                },
                oilLeaksTransmissionFluidCriticalThreshold = {
                    description = "Состояние жидкости трансмиссии, при которой используется критический шанс или ниже него.",
                    label = "Критическая пороговая передача",
                },
                oilLeaksTransmissionFluidThreshold = {
                    description = "Состояние жидкости, при котором может начаться утечка или ниже нее.",
                    label = "Пороговые значения жидкости для трансмиссии",
                },
                orderInstallLiftBypassVehicleClasses = {
                    description = "Классы транспортных средств, которые могут выполнять заказные работы, зависящие от движения, без авторемонтного подъемника.",
                    itemLabel = "Добавить класс транспортного средства",
                    label = "Классы подъемных объездных транспортных средств",
                    options = {
                        ["0"] = "Договоры",
                        ["1"] = "Седаны",
                        ["10"] = "Промышленный",
                        ["11"] = "Коммуникации",
                        ["12"] = "Автобусы",
                        ["13"] = "Циклы",
                        ["14"] = "Лодки",
                        ["15"] = "Вертолеты",
                        ["16"] = "Самолеты",
                        ["17"] = "Обслуживание",
                        ["18"] = "Чрезвычайная ситуация",
                        ["19"] = "Военные вопросы",
                        ["2"] = "внедорожники",
                        ["20"] = "Коммерческие",
                        ["21"] = "Поезда",
                        ["22"] = "Открытое колесо",
                        ["3"] = "Компании",
                        ["4"] = "Мышцы",
                        ["5"] = "Классика спорта",
                        ["6"] = "Спорт",
                        ["7"] = "Супер",
                        ["8"] = "мотоциклы",
                        ["9"] = "Внедорожные перевозки",
                    },
                },
                orderInstallLiftBypassVehicleModels = {
                    description = "Модели нерестящегося транспортного средства, которые могут выполнять заказные работы, зависящие от подъемника, без авторемонтного подъемника.",
                    itemLabel = "Модель транспорта",
                    label = "Модели объездных транспортных средств",
                },
                orderInstallNonMinigameDurationMs = {
                    description = "Миллисекунды, используемые для установки ступеней, которые не запускают мини-игру.",
                    label = "Простая продолжительность установки",
                },
                orderInstallNonMinigameVehicleClasses = {
                    description = "Идентификаторы класса транспортного средства, которые всегда используют обычную установку механика без специализированных лифтов или мини-игровых потоков.",
                    label = "Классы транспортных средств, не являющихся мини-игроками",
                },
                orderInstallNonMinigameVehicleModels = {
                    description = "Модели нереализованных транспортных средств, которые всегда используют обычную установку механика без специализированных лифтов или мини-игровых потоков.",
                    label = "Неминигамные модели транспортных средств",
                },
                partsDeliveryCompanyCard = {
                    description = "Позволить заказам на поставку запасных частей использовать средства компании.",
                    label = "Платежи по карточке предприятия",
                },
                partsDeliveryMode = {
                    description = "Держите стандартный физический поток доставки или добавьте полную доставку непосредственно в список коллекционеров игрока.",
                    label = "Обработка поставок",
                    options = {
                        player_inventory = "Игровой инвентарь",
                        standard = "Стандартный расход доставки",
                    },
                },
                partsDeliveryOpenDurationMs = {
                    description = "Миллисекунды требовались для распаковки готовых запчастей.",
                    label = "Открытая продолжительность",
                },
                partsDeliveryOwnCash = {
                    description = "Разрешить сотрудникам оплачивать материалы наличными.",
                    label = "Наличные",
                },
                partsDeliveryOwnCard = {
                    description = "Пусть игроки оплачивают заказы на поставку запчастей своими деньгами.",
                    label = "Платежи по собственной карте",
                },
                partsDeliveryTimeSeconds = {
                    description = "Секунды между заказом запчастей и подготовкой доставки.",
                    label = "Время доставки",
                },
                partsTheftCatalyticConverterItem = {
                    description = "Товарно-материальные запасы, присужденные при краже каталитического нейтрализатора.",
                    label = "Изделие каталитического нейтрализатора",
                },
                partsTheftDealerAccount = {
                    description = "Счет, используемый для краденых платежей дилеров, таких, как деньги или банк.",
                    label = "Счет платежа дилера",
                },
                partsTheftDealerItems = {
                    description = "Украденные вещи, которые покупает дилер, и их стоимость.",
                    itemLabel = "Продавец",
                    label = "Товары дилеров",
                },
                partsTheftDealerPayoutItem = {
                    description = "Продажная цена используется в качестве товарной суммы.",
                    label = "Выплата дилера",
                },
                partsTheftDealerPayoutType = {
                    description = "Выбрать, платит ли дилер на рамочный счет или предоставляет инвентарный товар.",
                    label = "Тип платежа дилера",
                    options = {
                        account = "Счёт",
                        item = "Предмет",
                    },
                },
                partsTheftDealerSellDistance = {
                    description = "Максимальное расстояние от дилера, чтобы продать украденные части.",
                    label = "Дилер продает дистанцию",
                },
                partsTheftDispatchCooldownSeconds = {
                    description = "За секунды до того, как одна и та же часть транспортного средства может создать другую диспетчерскую.",
                    label = "Задержка диспетчера",
                },
                partsTheftDispatchEnabled = {
                    description = "При краже колеса или каталитического нейтрализатора создать полицейскую отправку.",
                    label = "Отправка в полицию",
                },
                partsTheftDispatchJobs = {
                    description = "Профили, которые получают запчасти для кражи.",
                    itemLabel = "Название профессии",
                    label = "Работы диспетчера",
                },
                partsTheftDispatchMessage = {
                    description = "Сообщение указано на диспетчерской тревоге: поддерживает {plate}, {part} и {type}.",
                    label = "Отправка сообщения",
                },
                partsTheftDispatchTitle = {
                    description = "Заголовок указан в диспетчерской тревоге: поддерживает {plate}, {part} и {type}.",
                    label = "Название отправителя",
                },
                partsTheftItem = {
                    description = "Изделие, используемое для угона колес и каталитических нейтрализаторов.",
                    label = "Украсть инструмент",
                },
                partsTheftRemoveItemAfterUse = {
                    description = "Уберите инструмент кражи после успешного кражи.",
                    label = "Инструмент кражи",
                },
                partsTheftStolenWheelItem = {
                    description = "Запасы, присужденные при краже колес.",
                    label = "Украденное колесо",
                },
                priceType = {
                    description = "В процентах расходы рассчитываются на основе стоимости транспортных средств.",
                    label = "Тип цен",
                    options = {
                        class = "Класс транспортного средства",
                        fixed = "Стационарная",
                        percentage = "Процентная доля",
                    },
                },
                publicUsersSeePrices = {
                    description = "Когда это возможно, публичные клиенты платят, заказывая. Отключить это, чтобы создать неоплаченные заказы на механику.",
                    label = "Обвинение в совершении публичных приказов о самообслуживании",
                },
                subscriptionsAllowJobSubscriptions = {
                    description = "Разрешить уполномоченным боссам покупать подписку для всей своей профессии с использованием средств компании.",
                    label = "Подписка на компанию",
                },
                subscriptionsCurrency = {
                    description = "sky_base currency used to purchase subscriptions, for example bank.",
                    label = "Валюта платежей",
                },
                subscriptionsEnabled = {
                    description = "Активировать подписку на мастерские, терминалы для клиентов и скидку на подписку.",
                    label = "Включено",
                },
                subscriptionsMaximumDurations = {
                    description = "Максимальная продолжительность и опционы цен на модель подписки.",
                    label = "Максимальные сроки",
                },
                subscriptionsMaximumModels = {
                    description = "Максимум подписных моделей, которые мастерская может настроить в планшете.",
                    label = "Максимальные модели",
                },
                subscriptionsNpcEmoteClip = {
                    description = "Факультативная анимация, использованная при пустом сценарии.",
                    label = "NPC Эмот клип",
                },
                subscriptionsNpcEmoteDict = {
                    description = "Факультативный словарь анимации, используемый в случае пустого сценария.",
                    label = "Словарь эмот NPC",
                },
                subscriptionsNpcPedModel = {
                    description = "Модель Ped появилась на подписных терминалах, например, s_m_m_autoshop_01.",
                    label = "Модель NPC по умолчанию",
                },
                subscriptionsNpcScenario = {
                    description = "Факультативный сценарий GTA, такой, как World_BAR_CLIPBOARD. Оставьте пустым для использования эмотной анимации.",
                    label = "Сценарий NPC",
                },
                tuningBlockedPlates = {
                    description = "Транспортные средства, имеющие одну из этих пластин, не могут быть отрегулированы, установлены или удалены.",
                    itemLabel = "Номер",
                    label = "Заблокированные регулировочные пластины",
                },
                tuningWorkshopDistance = {
                    description = "Максимальное расстояние от точки регулировки самообслуживания для принятия требуемых мер по установке или удалению.",
                    label = "Расстояние, требуемое для мастерской",
                },
                tuningWorkshopRequireForInstall = {
                    description = "Необходимо установить порядок регулировки для начала и завершения работы вблизи точки регулировки самообслуживания.",
                    label = "Требовать мастерскую для установки",
                },
                tuningWorkshopRequireForRemoval = {
                    description = "Требует корректировки абсорбции для начала и завершения вблизи точки регулировки самообслуживания.",
                    label = "Потребность в рабочем совещании по удалению",
                },
                vehicleCareRepairDurationMs = {
                    description = "Продолжительность ремонтных работ в миллисекундах.",
                    label = "Продолжительность ремонта",
                },
                vehicleCareRepairFixRealisticWheelDamage = {
                    description = "Кроме того, при проведении ремонтных работ восстанавливаются реальные повреждения колес.",
                    label = "Реалистическое повреждение колеса",
                },
                vehicleCareRepairItem = {
                    description = "Товарно-материальные запасы, используемые при ремонте транспортного средства.",
                    label = "Предмет ремонта",
                },
                vehicleCareRepairMaxDistance = {
                    description = "Максимальное расстояние от транспортного средства при ремонте.",
                    label = "Максимальное расстояние ремонта",
                },
                vehicleCareRepairRemoveAfterUse = {
                    description = "Удалять ремонтную часть после использования.",
                    label = "Изделие для ремонтных работ",
                },
                vehicleCareRepairVehicleDamage = {
                    description = "Ремонт обычных GTA поврежденных транспортных средств при проведении ремонтных работ.",
                    label = "Исправлять повреждения транспортного средства",
                },
                vehicleCareRepairWearParts = {
                    description = "Выбрать, какие части износа и какие части оборудования для ремонта восстанавливаются. Отключить жидкость здесь, если масло, охлаждающая жидкость, тормозная жидкость или приводная жидкость требуют проведения диагностического ремонта.",
                    itemLabel = "Одеть часть",
                    label = "Ремонтные части",
                },
                vehicleCareWashItem = {
                    description = "Инвентаризация, которая использовалась для мытья транспортного средства.",
                    label = "Вымыть",
                },
                vehicleCareWashRemoveAfterUse = {
                    description = "Выбрать измойку после использования.",
                    label = "Стирка контузии",
                },
                vehicleCareWaxCleanKilometers = {
                    description = "Расстояние вощеного транспортного средства остается чистым.",
                    label = "Воск чистые километры",
                },
                vehicleCareWaxItem = {
                    description = "Товарно-материальные запасы, используемые для воска транспортного средства.",
                    label = "Вакс-продукт",
                },
                vehicleCareWaxRemoveAfterUse = {
                    description = "Удалить воск после использования.",
                    label = "Конструктивный воск",
                },
                vehicleClassPricing = {
                    description = "Переоценить тип цен и множитель затрат для каждого класса транспортных средств класса GTA.",
                    label = "Ценообразование класса автотранспортных средств",
                },
                wearParts = {
                    description = "Изношенные части транспортного средства, расстояние их эксплуатации, требуемый ремонт, расход продукции и установка потока.",
                    fields = {
                        flow = {
                            options = {
                                catalytic_converter = "Каталитический нейтрализатор",
                                fluid_refill = "Заправка жидкостью",
                                hood_install = "Установка Hood",
                                oil_change = "Изменение объема нефти",
                                performance = "Производительность",
                                underbody_neon = "Подбородок/подъем",
                                wheel = "Колесо",
                            },
                        },
                    },
                    itemLabel = "Одеть часть",
                    label = "Одеть части",
                },
                wheelDamageDefaultMultiplier = {
                    description = "Множитель повреждения базового колеса.",
                    label = "Множитель по умолчанию",
                },
                wheelDamageDeformationAngleThreshold = {
                    description = "Точки, в которых пробник деформации не указывает обратно на кузов транспортного средства.",
                    label = "Порог угла проекции",
                },
                wheelDamageDeformationDamageIncrement = {
                    description = "К каждой восстановительной итерации добавилась дополнительная сила.",
                    label = "Повреждение в результате деформации",
                },
                wheelDamageDeformationEnabled = {
                    description = "Улавливание и восстановление тяжестей тела во время восстановления геометрии ремонта шин.",
                    label = "Ремонтная деформация",
                },
                wheelDamageDeformationInitialDamage = {
                    description = "Применение силы при восстановлении вмятины.",
                    label = "Повреждения в результате первоначальной деформации",
                },
                wheelDamageDeformationMaxIterations = {
                    description = "Максимальный набор пропусков транспортного средства, используемых для восстановления вмятины.",
                    label = "Деформационные итерации",
                },
                wheelDamageDeformationThreshold = {
                    description = "Минимальная обнаруженная величина деформации для хранения.",
                    label = "Пороговая деформация",
                },
                wheelDamageOffroadWheelsMultiplier = {
                    description = "Множитель используется при наличии внедорожных колес транспортного средства.",
                    label = "Множитель колес вне дороги",
                },
                wheelDamageRepairInstantDamageReapplyPasses = {
                    description = "После восстановления геометрии колеса происходит дополнительное мгновенное восстановление неколесного повреждения.",
                    label = "Пропуски с повторным подачей ущерба",
                },
                wheelDamageRepairInstantWheelStateReapplyPasses = {
                    description = "Дополнительные мгновенные проходы для шин, которые после ремонта колеса всё ещё отсутствуют или спущены.",
                    label = "Повторное прохождение колесного состояния",
                },
                wheelDamageRepairPreserveNonWheelDamage = {
                    description = "Удерживайте кузов, двигатель, окна, двери, грязь и визуальные повреждения, когда ремонт шин восстанавливает геометрию колес.",
                    label = "Защитить транспортное средство от повреждения",
                },
                wheelDamageRepairQuietWindowRemoval = {
                    description = "Возвращайте разбитые окна без громкого разбитого эффекта, где это возможно.",
                    label = "Тихие разбитые окна",
                },
                wheelDamageRepairSilentPoppedReapply = {
                    description = "Повторно применять шины, дезинфицирующие шины, без инициирования нового звука или воздействия на порожние шины.",
                    label = "Повторная подача шины в спущенном состоянии",
                },
                wheelDamageTyreRepairAttachDistance = {
                    description = "Максимальное расстояние от поврежденной или отсутствующей шины для приведения в действие установки.",
                    label = "Расстояние между шинами",
                },
                wheelDamageTyreRepairCarJackRemoveDistance = {
                    description = "Максимальное расстояние от установленного вагона для удаления.",
                    label = "Удалять дистанцию",
                },
                wheelDamageVehicleClassMultipliers = {
                    description = "Множители повреждений на GTA транспортных средств класса.",
                    itemLabel = "Класс транспортного средства",
                    label = "Множители класса транспортного средства",
                },
                vehicleCareRepairBlockForNonMechanicsWhenMechanicsOnDuty = {
                    label = "Блокировать другие профессии, когда механики на службе",
                },
                allowsprint = {
                    label = "Разрешить спринт с коробками доставки",
                },
            },
            tuningCategories = {
                bodywork = "Кузов",
                electronics = "ECU и электроника автомобиля",
                engineSounds = "Звуки двигателя",
                handling = "Управляемость",
                lights = "Освещение",
                other = "Прочее",
                paint = "Покраска",
                performance = "Производительность",
                stance = "Стенс",
                wheels = "Колёса",
            },
            advancedPricingPreview = {
                compact = "Хонда/договор",
                sports = "Спортивный автомобиль",
                super = "Суперкар",
            },
            configs = {
                sky_mechanicjob = {
                    subtitle = "Настройте работы механика, магазины, транспорт и точки мастерских.",
                    title = "Работы механика",
                },
            },
            fields = {
                quantity = "Количество",
            },
            settingValues = {
                air_filter = "Воздушный фильтр",
                brake_fluid = "Тормозная жидкость",
                brake_pads = "Тормозные колодки",
                catalytic_converter = "Катализатор",
                clutch = "Сцепление",
                coolant = "Антифриз",
                engine_oil = "Моторное масло",
                inverter = "Инвертор",
                spark_plugs = "Свечи зажигания",
                suspension = "Подвеска",
                traction_battery = "Тяговая батарея",
                transmission_fluid = "Трансмиссионная жидкость",
                tyres = "Шины",
                vehicleClass_0 = "Договоры",
                vehicleClass_1 = "Седаны",
                vehicleClass_10 = "Промышленный",
                vehicleClass_11 = "Коммуникации",
                vehicleClass_12 = "Автобусы",
                vehicleClass_13 = "Циклы",
                vehicleClass_14 = "Лодки",
                vehicleClass_15 = "Вертолеты",
                vehicleClass_16 = "Самолеты",
                vehicleClass_17 = "Обслуживание",
                vehicleClass_18 = "Чрезвычайная ситуация",
                vehicleClass_19 = "Военные вопросы",
                vehicleClass_2 = "внедорожники",
                vehicleClass_20 = "Коммерческие",
                vehicleClass_21 = "Поезда",
                vehicleClass_22 = "Открытое колесо",
                vehicleClass_3 = "Компании",
                vehicleClass_4 = "Мышцы",
                vehicleClass_5 = "Классика спорта",
                vehicleClass_6 = "Спорт",
                vehicleClass_7 = "Супер",
                vehicleClass_8 = "мотоциклы",
                vehicleClass_9 = "Внедорожные перевозки",
            },
            tuningOptions = {
                antilag_enabled = {
                    label = "Антилаг",
                    values = {
                        [0] = "Отключено",
                        [1] = "Стандарт GTA",
                        [2] = "Уличные хлопки",
                        [3] = "Гоночный Anti-Lag",
                        [4] = "Раллийный Anti-Lag",
                    },
                },
                electronic_automatic_hazards = {
                    label = "Автоматическая аварийка",
                    values = {
                        [0] = "Выкл.",
                        [1] = "Вкл.",
                    },
                },
                electronic_brake_lights = {
                    label = "Стоп-сигналы",
                    values = {
                        [0] = "Нормально",
                        [1] = "Экстренное мигание",
                        [2] = "Выкл.",
                    },
                },
                electronic_engine_tune = {
                    label = "ПО двигателя",
                    values = {
                        [0] = "Запас",
                        [1] = "Этап 1",
                        [2] = "Этап 2",
                        [3] = "Этап 3",
                        [4] = "Этап 4",
                    },
                },
                electronic_headlight_brightness = {
                    label = "Яркость фар",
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
                    label = "Дальний свет по гудку",
                    values = {
                        [0] = "Выкл.",
                        [1] = "Вкл.",
                    },
                },
                electronic_idle_rpm = {
                    label = "Обороты холостого хода",
                    values = {
                        [0] = "Запас",
                        [1] = "20%",
                        [2] = "30%",
                        [3] = "40%",
                        [4] = "50%",
                    },
                },
                electronic_interior_light = {
                    label = "Салонное освещение",
                    values = {
                        [0] = "Нормально",
                        [1] = "Красный",
                    },
                },
                electronic_mood_color = {
                    label = "Светлый цвет",
                    values = {
                        [0] = "Выкл.",
                        [1] = "Красный",
                        [10] = "Лайм",
                        [11] = "Бирюзовый",
                        [12] = "Индиго",
                        [13] = "Белый",
                        [14] = "Тёплый белый",
                        [15] = "Холодный белый",
                        [16] = "Янтарный",
                        [2] = "Синий",
                        [3] = "Зелёный",
                        [4] = "Голубой",
                        [5] = "Пурпурный",
                        [6] = "Жёлтый",
                        [7] = "Оранжевый",
                        [8] = "Фиолетовый",
                        [9] = "Розовый",
                    },
                },
                electronic_mood_intensity = {
                    label = "Яркость подсветки",
                    values = {
                        [0] = "Тусклый",
                        [1] = "Нормально",
                        [2] = "Яркий",
                    },
                },
                electronic_radio_power = {
                    label = "Питание радио",
                    values = {
                        [0] = "Выкл.",
                        [1] = "Вкл.",
                    },
                },
                electronic_throttle_response = {
                    label = "Отклик газа",
                    values = {
                        [0] = "Больше сцепления",
                        [1] = "Агрессивный",
                    },
                },
                electronic_wheelie_tune = {
                    label = "Настройка wheelie",
                    values = {
                        [0] = "Выкл.",
                        [1] = "Мягкий",
                        [2] = "Интенсивный",
                    },
                },
            },
            vehicleClassLabel = "Класс {id} {name}",
        },
    },
}
