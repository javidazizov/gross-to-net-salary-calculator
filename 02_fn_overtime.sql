/*
  Layihə: Overtime (iş vaxtından artıq iş) hesablanması
  Verilənlər bazası: Oracle PL/SQL
  Funksiya: FN_OVERTIME

  Funksiya:
    1. Calendar cədvəlindən həmin tarix üçün aylıq iş saatı normasını alır.
    2. Bir iş saatının dəyərini hesablayır.
    3. Overtime saatlarını ikiqat tariflə hesablayır.
    4. Overtime məbləğini Gross əməkhaqqına əlavə edir.
    5. Yekun Gross məbləğini FN_NET_SALARY funksiyasına ötürür.
    6. Ümumi Net əməkhaqqını qaytarır.

  Qeyd:
    Bu funksiya vaxtamuzd ödəniş modeli və ikiqat saatlıq tarif fərziyyəsi
    əsasında qurulub. Əmək müqaviləsi, kollektiv müqavilə və tətbiq olunan
    əmək qanunvericiliyi üzrə konkret hesablanma qaydası ayrıca yoxlanmalıdır.
*/

CREATE OR REPLACE FUNCTION fn_overtime (
    p_gross           IN NUMBER,   -- Gross maaş
    p_sector          IN NUMBER,   -- 0 = Özəl, 1 = Dövlət
    p_exemption       IN NUMBER DEFAULT 0,
    p_union_rate      IN NUMBER DEFAULT 0,
    p_overtime_date   IN DATE,     -- Overtime tarixi
    p_overtime_hours  IN NUMBER    -- Overtime saatı
)
RETURN NUMBER
IS
    v_monthly_hours   NUMBER := 0;
    v_hourly_rate     NUMBER := 0;
    v_overtime_gross  NUMBER := 0;
    v_total_gross     NUMBER := 0;
    v_total_net       NUMBER := 0;
BEGIN
    ----------------------------------------------------------------------
    -- 1. Daxil edilən parametrlərin yoxlanılması
    ----------------------------------------------------------------------

    IF p_gross IS NULL OR p_gross < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20011,
            'Gross əməkhaqqı mənfi ola bilməz və NULL ola bilməz.'
        );
    END IF;

    IF p_sector IS NULL OR p_sector NOT IN (0, 1) THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'p_sector 0 (özəl) və ya 1 (dövlət) olmalıdır.'
        );
    END IF;

    IF p_overtime_date IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20013,
            'Overtime tarixi mütləq qeyd edilməlidir.'
        );
    END IF;

    IF p_overtime_hours IS NULL OR p_overtime_hours <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20014,
            'Overtime saatı sıfırdan böyük olmalıdır.'
        );
    END IF;

    IF NVL(p_exemption, 0) < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20015,
            'Güzəşt məbləği mənfi ola bilməz.'
        );
    END IF;

    IF NVL(p_union_rate, 0) < 0 OR NVL(p_union_rate, 0) > 1 THEN
        RAISE_APPLICATION_ERROR(
            -20016,
            'Həmkarlar ittifaqı faizi 0 ilə 1 arasında olmalıdır.'
        );
    END IF;

    ----------------------------------------------------------------------
    -- 2. Aylıq iş saatı normasının Calendar cədvəlindən alınması
    ----------------------------------------------------------------------

    BEGIN
        SELECT monthly_work_hours
        INTO v_monthly_hours
        FROM calendar
        WHERE full_date = TRUNC(p_overtime_date);

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20017,
                'Göstərilən tarix üçün Calendar cədvəlində məlumat tapılmadı.'
            );

        WHEN TOO_MANY_ROWS THEN
            RAISE_APPLICATION_ERROR(
                -20018,
                'Calendar cədvəlində göstərilən tarix üçün birdən çox qeyd var.'
            );
    END;

    IF v_monthly_hours IS NULL OR v_monthly_hours <= 0 THEN
        RAISE_APPLICATION_ERROR(
            -20019,
            'Aylıq iş saatı norması sıfırdan böyük olmalıdır.'
        );
    END IF;

    ----------------------------------------------------------------------
    -- 3. Bir iş saatının dəyərinin hesablanması
    ----------------------------------------------------------------------

    v_hourly_rate := p_gross / v_monthly_hours;

    ----------------------------------------------------------------------
    -- 4. Overtime məbləğinin hesablanması (ikiqat tarif)
    ----------------------------------------------------------------------

    v_overtime_gross :=
        v_hourly_rate * 2 * p_overtime_hours;

    ----------------------------------------------------------------------
    -- 5. Overtime daxil olmaqla yeni Gross məbləği
    ----------------------------------------------------------------------

    v_total_gross := p_gross + v_overtime_gross;

    ----------------------------------------------------------------------
    -- 6. Yeni Gross əsasında Net əməkhaqqının hesablanması
    ----------------------------------------------------------------------

    v_total_net :=
        fn_net_salary(
            p_gross      => v_total_gross,
            p_sector     => p_sector,
            p_exemption  => p_exemption,
            p_union_rate => p_union_rate
        );

    ----------------------------------------------------------------------
    -- 7. Ümumi Net əməkhaqqının qaytarılması
    ----------------------------------------------------------------------

    RETURN ROUND(v_total_net, 2);

END fn_overtime;
/
