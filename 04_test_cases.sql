/*
  TEST SORĞULARI
  Qeyd:
    Nəticələri rəsmi payroll hesablaması ilə müqayisə etməzdən əvvəl
    tətbiq olunan güzəştləri və sektor təsnifatını yoxlayın.
*/

-- 1. Özəl, qeyri-neft-qaz sektoru: 1,800 AZN Gross, 200 AZN güzəşt
SELECT fn_net_salary(
           p_gross      => 1800,
           p_sector     => 0,
           p_exemption  => 200,
           p_union_rate => 0
       ) AS net_salary
FROM dual;

-- 2. Özəl, qeyri-neft-qaz sektoru: 9,000 AZN Gross
SELECT fn_net_salary(
           p_gross      => 9000,
           p_sector     => 0,
           p_exemption  => 0,
           p_union_rate => 0.01
       ) AS net_salary
FROM dual;

-- 3. Dövlət sektoru: 2,000 AZN Gross, 200 AZN güzəşt
SELECT fn_net_salary(
           p_gross      => 2000,
           p_sector     => 1,
           p_exemption  => 200,
           p_union_rate => 0
       ) AS net_salary
FROM dual;

-- 4. Overtime nümunəsi.
-- Calendar cədvəlində 2026-11-01 tarixi üçün qeyd olmalıdır.
SELECT fn_overtime(
           p_gross          => 1800,
           p_sector         => 0,
           p_exemption      => 200,
           p_union_rate     => 0,
           p_overtime_date  => DATE '2026-11-01',
           p_overtime_hours => 5
       ) AS total_net_salary
FROM dual;
