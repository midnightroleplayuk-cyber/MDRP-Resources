JobConfigLocales["sky_jobcreator:ru"] = {
    Nui = {
        workshopConfig = {
            creatorSections = { stations = { label = "Станции", entryLabel = "Станция", entryPluralLabel = "Станции" } },
            jobDocuments = {
                title = "Реестр документов",
                description = "Чтение и печать документов этой работы.",
                templates = "Шаблоны",
                hint = "Для полей используйте {{CUSTOMER}}. {{AUTHOR}}, {{JOB}} и {{DATE}} заполняются автоматически.",
                key = "Технический ключ",
                label = "Шаблон",
                body = "Текст шаблона",
                active = "Активен",
                enabled = "Реестр документов",
            },
            configs = {
                sky_jobscreator = { title = "Творец", subtitle = "Управляйте работами, рангами и значениями по умолчанию для новых записей." },
                sky_jobscreator_gangs = { title = "Создатель банды", subtitle = "Управляйте нативными бандами и их рангами." },
            },
            extensions = {
                billingPrices = {   itemLabel = "Позиция счёта" },
            },
            billingFields = {
                enabled = "Выставлять счета", reason = "Код причины", label = "Отображаемое имя", amount = "Сумма",
            },
            settingSections = {
                creatorDefaults = "Новые работы",
                creatorGrades = "Стандартные ранги",
            },
            settings = {
                creatorDefaultJobType = {
                    label = "Тип работы по умолчанию",
                    description = "Классификация фреймворка для новых работ QBCore/Qbox, например civ, police или ems.",
                },
                creatorDefaultDuty = {
                    label = "Начинать на службе",
                    description = "Настройка по умолчанию для новых профессий QBCore/Qbox: при назначении профессии игрок заступает на службу. При входе это действует только при включённом ForceJobDefaultDutyAtLogin. Отдельная профессия для состояния вне службы настраивается независимо.",
                },
                creatorOffDutyPay = {
                    label = "Зарплата вне службы",
                    description = "Начальное правило выплаты зарплаты вне службы для новых работ QBCore/Qbox.",
                },
                creatorInitialGradeName = {
                    label = "Техническое имя ранга",
                    description = "Внутреннее имя ранга 0 по умолчанию. Используйте строчные латинские буквы, цифры и подчёркивания. Имя boss зарезервировано для ранга 1.",
                },
                creatorInitialGradeLabel = {
                    label = "Отображаемое имя ранга",
                    description = "Отображаемое имя первого ранга новой работы или банды по умолчанию.",
                },
                creatorInitialGradeSalary = {
                    label = "Начальная зарплата",
                    description = "Зарплата по умолчанию для рангов новой работы. Банды не получают зарплату.",
                },
                creatorInitialGradeBoss = {
                    label = "Права руководителя",
                    description = "Начальный флаг руководителя для ранга 1 новых работ и банд QBCore/Qbox.",
                },
                creatorInitialGradeBankAuth = {
                    label = "Доступ к счёту работы",
                    description = "Начальные банковские права ранга 1 новых работ QBCore/Qbox. Банды не используют эти права.",
                },
            },
        },
    },
}

