/*
  Layihə: Gross-dan Net əməkhaqqının hesablanması
  Verilənlər bazası: Oracle PL/SQL
  Funksiya: FN_NET_SALARY

  p_sector:
    0 - Özəl sektor (qeyri-neft-qaz)
    1 - Dövlət sektoru

  Qeyd:
    p_exemption yalnız əməkhaqqı 2,500 AZN-dək olduqda və işçi
    qanunvericilikdə nəzərdə tutulan güzəştə hüququ olduqda tətbiq edilir.
    Əsas iş yeri üzrə 200 AZN güzəştə uyğun gələn işçi üçün p_exemption = 200
    ötürülməlidir. Digər hallarda 0 ötürülməlidir.

  Bu model 2026-cı il üçün nəzərdə tutulmuşdur. Gələcək illərdə vergi
  dərəcələri dəyişə bilər. Real əməkhaqqı hesablamasında tətbiq olunan
  qaydaları və işçinin fərdi güzəştlərini ayrıca yoxlayın.
*/

CREATE OR REPLACE FUNCTION fn_net_salary (
    p_gross      IN NUMBER,              -- Gross əmək haqqı
    p_sector     IN NUMBER,              -- 0 = Özəl, 1 = Dövlət
    p_exemption  IN NUMBER DEFAULT 0,    -- Vergi güzəşti (AZN)
    p_union_rate IN NUMBER DEFAULT 0     -- Faiz (məs: 0.01 = 1%)
)
RETURN NUMBER
IS
    v_taxable     NUMBER := 0;
    v_income_tax  NUMBER := 0;
    v_dsmf        NUMBER := 0;
    v_unemploy    NUMBER := 0;
    v_health      NUMBER := 0;
    v_union_fee   NUMBER := 0;
    v_net         NUMBER := 0;
BEGIN
    ----------------------------------------------------------------------
    -- 1. Daxil edilən parametrlərin yoxlanılması
    ----------------------------------------------------------------------

    IF p_gross IS NULL OR p_gross < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Gross əmək haqqı mənfi ola bilməz və NULL ola bilməz.'
        );
    END IF;

    IF p_sector IS NULL OR p_sector NOT IN (0, 1) THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'p_sector 0 (özəl) və ya 1 (dövlət) olmalıdır.'
        );
    END IF;

    IF NVL(p_exemption, 0) < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20003,
            'Güzəşt məbləği mənfi ola bilməz.'
        );
    END IF;

    IF NVL(p_union_rate, 0) < 0 OR NVL(p_union_rate, 0) > 1 THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Həmkarlar ittifaqı faizi 0 ilə 1 arasında olmalıdır. Məsələn: 1% = 0.01.'
        );
    END IF;

    ----------------------------------------------------------------------
    -- 2. Gəlir vergisi üçün vergiyə cəlb olunan məbləğ
    ----------------------------------------------------------------------

    v_taxable := p_gross;

    -- 200 AZN güzəşt yalnız aylıq gəlir 2,500 AZN-dək olduqda tətbiq edilir.
    IF p_gross <= 2500 THEN
        v_taxable := GREATEST(p_gross - NVL(p_exemption, 0), 0);
    END IF;

    ----------------------------------------------------------------------
    -- 3. Gəlir vergisi (Income Tax)
    ----------------------------------------------------------------------

    IF p_sector = 0 THEN

        -- Özəl sektor (qeyri-neft-qaz), 2026-cı il
        IF p_gross <= 2500 THEN
            v_income_tax := v_taxable * 0.03;

        ELSIF p_gross <= 8000 THEN
            v_income_tax := 75 + (p_gross - 2500) * 0.10;

        ELSE
            v_income_tax := 625 + (p_gross - 8000) * 0.14;
        END IF;

    ELSE

        -- Dövlət sektoru
        IF p_gross <= 2500 THEN
            v_income_tax := v_taxable * 0.14;

        ELSE
            v_income_tax := 350 + (p_gross - 2500) * 0.25;
        END IF;

    END IF;

    ----------------------------------------------------------------------
    -- 4. Məcburi dövlət sosial sığorta haqqı (DSMF)
    ----------------------------------------------------------------------

    IF p_sector = 0 THEN

        -- Özəl sektor (qeyri-neft-qaz): işçinin payı
        IF p_gross <= 200 THEN
            v_dsmf := p_gross * 0.03;

        ELSIF p_gross <= 8000 THEN
            v_dsmf := 6 + (p_gross - 200) * 0.10;

        ELSE
            v_dsmf := 786 + (p_gross - 8000) * 0.10;
        END IF;

    ELSE

        -- Dövlət sektoru: işçinin payı
        v_dsmf := p_gross * 0.03;

    END IF;

    ----------------------------------------------------------------------
    -- 5. İşsizlikdən sığorta haqqı (işçinin payı)
    ----------------------------------------------------------------------

    v_unemploy := p_gross * 0.005;

    ----------------------------------------------------------------------
    -- 6. İcbari tibbi sığorta haqqı (işçinin payı)
    ----------------------------------------------------------------------

    IF p_sector = 0 THEN

        -- Özəl sektor (qeyri-neft-qaz): 2,500 AZN həddi
        IF p_gross <= 2500 THEN
            v_health := p_gross * 0.02;

        ELSE
            v_health := 50 + (p_gross - 2500) * 0.005;
        END IF;

    ELSE

        -- Dövlət sektoru: 8,000 AZN həddi
        IF p_gross <= 8000 THEN
            v_health := p_gross * 0.02;

        ELSE
            v_health := 160 + (p_gross - 8000) * 0.005;
        END IF;

    END IF;

    ----------------------------------------------------------------------
    -- 7. Həmkarlar ittifaqı tutulması
    ----------------------------------------------------------------------

    v_union_fee := p_gross * NVL(p_union_rate, 0);

    ----------------------------------------------------------------------
    -- 8. Net əməkhaqqının hesablanması
    ----------------------------------------------------------------------

    v_net :=
          p_gross
        - v_income_tax
        - v_dsmf
        - v_unemploy
        - v_health
        - v_union_fee;

    RETURN ROUND(v_net, 2);

END fn_net_salary;
/
