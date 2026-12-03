У межах лабораторної роботи №5 застосунок на Flask і база даних animator_booking_db доповнені збережуваними програмами MySQL та API-маршрутами для їх виклику

Нові таблиці
  - `animator_review` — відгуки про аніматорів (зв’язок `1:M` з `animator`, цілісність реалізована тригерами `trg_review_before_insert`, `trg_review_before_update`, `trg_animator_before_delete_reviews` замість фізичного `FOREIGN KEY`).
  - `city_delete_log` — журнал видалених міст (заповнюється тригером `trg_city_after_delete_log`).
Збережені процедури та функція:
  - `sp_insert_city` — параметризована вставка міста з поверненням `id`.
  - `sp_link_animator_program_by_names` — зв’язування аніматора з програмою (`M:M`) за назвами.
  - `sp_insert_10_noname_cities` — пакетне додавання 10 записів `Noname№`.
  - `fn_get_avg_hourly_rate` та `sp_show_animators_with_avg_rate` — обчислення середнього показника та вивід списку аніматорів разом із ним.
  - `sp_split_cities_randomly_cursor` — розподіл міст між двома таблицями за допомогою курсора.
Тригери валідації та аудиту:
  - `trg_animator_no_double_zero` — заборона значень із двома нулями наприкінці в `experience_years`.
  - `trg_city_after_delete_log` — логування видалення міста та часу події.
  - `trg_review_allowed_names` — перевірка допустимих імен авторів відгуку.
Back-end:
  - Додано Blueprint `stored_programs` із префіксом `/api/stored` для виклику процедур через HTTP-запити.
