# Gross to Net Salary & Overtime Calculator

**Oracle PL/SQL | Payroll Calculation | Azerbaijan**

## Layihə haqqında

Bu layihə Oracle PL/SQL vasitəsilə əməkhaqqı hesablamalarının iki mərhələsini nümayiş etdirir:

1. Gross əməkhaqqından Net əməkhaqqının hesablanması.
2. İş vaxtından artıq işlənmiş saatların (Overtime) hesablanması və həmin məbləğ nəzərə alınmaqla ümumi Net əməkhaqqının yenidən hesablanması.

Layihə fərdi tədris və portfolio məqsədilə hazırlanmış praktiki PL/SQL nümunəsidir.

## Funksiyalar

### 1. `FN_NET_SALARY`

Gross əməkhaqqı əsasında işçinin Net əməkhaqqını hesablayır.

Hesablamaya daxildir:
- Gəlir vergisi;
- Məcburi dövlət sosial sığorta haqqı (işçinin payı);
- İşsizlikdən sığorta haqqı (işçinin payı);
- İcbari tibbi sığorta haqqı (işçinin payı);
- İstəyə bağlı həmkarlar ittifaqı tutulması.

Parametrlər:

| Parametr | İzah |
|---|---|
| `p_gross` | Aylıq Gross əməkhaqqı (AZN) |
| `p_sector` | `0` — özəl qeyri-neft-qaz sektoru; `1` — dövlət sektoru |
| `p_exemption` | Tətbiq olunması uyğun olduqda vergi güzəşti (AZN) |
| `p_union_rate` | Həmkarlar ittifaqı tutulmasının payı; `0.01` = 1% |

`p_exemption` standart olaraq `0`-dır. Əsas iş yeri üzrə 200 AZN güzəştə hüququ olan işçi üçün `p_exemption => 200` ötürülməlidir. Funksiya bu güzəşti aylıq Gross 2,500 AZN-dək olduqda tətbiq edir.

### 2. `FN_OVERTIME`

Overtime məbləğini hesablayaraq Gross əməkhaqqına əlavə edir və `FN_NET_SALARY` funksiyasını çağırır.

Hesablama ardıcıllığı:
1. `CALENDAR` cədvəlindən tarixə uyğun aylıq iş saatı normasını alır.
2. Saatlıq tarif = aylıq Gross / aylıq iş saatı norması.
3. Overtime Gross = saatlıq tarif × 2 × overtime saatı.
4. Yeni Gross = aylıq Gross + Overtime Gross.
5. Yeni Gross əsasında ümumi Net əməkhaqqını hesablayır.

Bu funksiya ümumi Net əməkhaqqını qaytarır; yalnız overtime hissəsinin Net məbləğini deyil.

## Faylların strukturu

- `01_fn_net_salary.sql` — Gross-dan Net əməkhaqqının hesablanması.
- `02_fn_overtime.sql` — Overtime hesablanması.
- `03_calendar_table_template.sql` — Calendar cədvəlinin nümunə strukturu.
- `04_test_cases.sql` — Funksiyaların test sorğuları.

## Quraşdırılma və icra

1. Oracle SQL Developer proqramını açın və verilənlər bazasına qoşulun.
2. Lazımdırsa, `03_calendar_table_template.sql` faylı əsasında `CALENDAR` cədvəlini yaradın.
3. `CALENDAR` cədvəlinə hər tarix üçün unikal qeyd və həmin ayın iş saatı normasını daxil edin.
4. `01_fn_net_salary.sql` faylını icra edin.
5. `02_fn_overtime.sql` faylını icra edin.
6. `04_test_cases.sql` faylındakı test sorğularını icra edin.

Hər SQL faylını SQL Developer-də **F5 (Run Script)** ilə icra etmək olar.

## Hesablama modeli və məhdudiyyətlər

- Vergi və sığorta hesablamaları 2026-cı il üçün nəzərdə tutulmuş modelə əsaslanır.
- `p_sector = 0` yalnız qeyri-neft-qaz özəl sektorunu ifadə edir.
- `p_sector = 1` dövlət sektoru üçün nəzərdə tutulub. Neft-qaz özəl sektoru ayrıca parametr kimi modelləşdirilməyib.
- 200 AZN güzəşt yalnız qanunvericilikdə nəzərdə tutulan şərtlər ödənildikdə tətbiq edilməlidir.
- Həmkarlar ittifaqı tutulması nümunə parametridir; faktiki tutulma işçinin üzvlüyü və tətbiq olunan qaydalardan asılıdır.
- Overtime funksiyası aylıq Gross / aylıq iş saatı norması düsturundan və ikiqat saatlıq tarifdən istifadə edir. Əmək müqaviləsi, iş rejimi və tətbiq olunan hüquqi qaydalar ayrıca yoxlanmalıdır.
- İşəgötürənin ödədiyi sığorta haqları Net maaşdan çıxılmır və bu layihənin hesablamasına daxil edilməyib.

Vergi, sığorta və əmək qanunvericiliyi dəyişə bilər. Bu layihə tədris/portfolio məqsədlidir və rəsmi payroll, vergi bəyannaməsi və ya hüquqi məsləhəti əvəz etmir. Real istifadədən əvvəl qüvvədə olan rəsmi qaydalar, fərdi güzəştlər və sektor təsnifatı yoxlanmalıdır.

## Texnologiyalar

- Oracle Database
- PL/SQL
- User-defined Functions
- Conditional Logic
- Exception Handling
- SQL SELECT statements
