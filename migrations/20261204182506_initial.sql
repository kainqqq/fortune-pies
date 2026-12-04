CREATE TABLE predictions (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    prediction  TEXT NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO predictions (prediction) VALUES
    ('Удача уже рядом'),
    ('Сегодня хороший день для смелого шага'),
    ('Тебя ждёт приятная новость'),
    ('Не спеши с ответом — подумай до утра'),
    ('Дорога окажется короче, чем кажется'),
    ('Старый друг напомнит о себе'),
    ('Маленькая привычка изменит большую картину'),
    ('Отказ сегодня — это освободившееся место завтра'),
    ('Проверь то, что давно откладывал'),
    ('Тишина тоже бывает ответом');
