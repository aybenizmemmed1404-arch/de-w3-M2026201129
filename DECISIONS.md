# Qərarlar Jurnalı (DECISIONS.md)

1. **Dənəvərlik (Granularity)**: `fact_events` cədvəli hər bir konkret hadisə səviyyəsində saxlanılır.
2. **Surroqat Açar**: `dim_person` üçün SCD Tip 2 versiyalarını ayırmaq məqsədilə `person_key` surroqat açarı istifadə olunur.
3. **SCD Tipi**: Şəxslərin filial və plan dəyişikliklərinin tarixçəsini saxlamaq üçün SCD Tip 2 (`valid_from`, `valid_to`, `is_current`) tətbiq edilib.
