/*
  Calendar cədvəli üçün nümunə struktur.

  full_date hər təqvim günü üçün unikal olmalıdır.
  monthly_work_hours həmin günün aid olduğu ay üzrə iş saatı normasını saxlayır.

  Mövcud Calendar cədvəliniz varsa, bu CREATE TABLE skriptini yenidən
  icra etməyin. Mövcud sütun adlarının və məlumat tiplərinin uyğunluğunu yoxlayın.
*/

CREATE TABLE calendar (
    full_date          DATE           NOT NULL,
    monthly_work_hours NUMBER(6,2)    NOT NULL,

    CONSTRAINT pk_calendar PRIMARY KEY (full_date),
    CONSTRAINT chk_calendar_hours CHECK (monthly_work_hours > 0)
);

-- Nümunə qeyd. Tarixi və iş saatı normasını real təqvim məlumatına uyğun dəyişin.
-- INSERT INTO calendar (full_date, monthly_work_hours)
-- VALUES (DATE '2026-11-01', 160);
--
-- COMMIT;
