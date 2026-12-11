---
status: active
decided: 2026-12-09
by: owner
---
# Phosphor in place of SF Symbols

Решение: интерфейс Tenra, Dalada и Platina рисует иконки набором Phosphor (2.1.1, MIT). Иконки
живут в DesignKit собственными SF-символами (custom symbols), приложения получают их оттуда.
Имена в коде и в данных остаются именами символов Apple: DesignKit показывает вместо каждого
свою иконку Phosphor, а символ Apple там, где пары нет. Siri и App Shortcuts остаются на
символах Apple: собственные символы туда не попадают. Пикер иконок (Tenra: категории, счета,
цели) при Phosphor предлагает только иконки с парой Phosphor, по одной на форму: меньше форм, но
один стиль.

Почему: владелец сравнил наборы (Phosphor, Tabler, Lucide, Material Symbols) на странице
сравнения и 20 иконок Phosphor на телефоне, в Gallery 8.27.0 (166), Foundations → Icons
(2026-12-09: «Мне нравится phosphor. Добавляем в designkit и оттуда раскатываем на все
проекты»). Только у Phosphor у каждой формы есть и толщины, и заливка: это прямая замена
начертаний и `.fill` у символов Apple.

Как: [plans/2026-12-08-icon-set-design.md](../archive/plans/2026-12-08-icon-set-design.md) (дизайн) и
[plans/2026-12-09-phosphor-rollout.md](../archive/plans/2026-12-09-phosphor-rollout.md) (план работ).
