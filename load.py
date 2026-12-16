import csv
import psycopg2

DB_CONN = "dbname=de_w3 user=postgres password=postgres host=localhost"

def load_all():
    conn = psycopg2.connect(DB_CONN)
    cur = conn.cursor()

    cur.execute("""
        INSERT INTO dim_date (date, year, month, day)
        SELECT d::date, EXTRACT(YEAR FROM d), EXTRACT(MONTH FROM d), EXTRACT(DAY FROM d)
        FROM generate_series('2026-01-01'::date, '2026-12-31'::date, '1 day'::interval) d
        ON CONFLICT (date) DO NOTHING;
    """)

    with open("kitabxana_items_20261129.csv", "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            cur.execute("""
                INSERT INTO dim_item (item_id, title, category, price)
                VALUES (%s, %s, %s, %s) ON CONFLICT (item_id) DO NOTHING;
            """, (int(row['item_id']), row['title'], row['category'], float(row['price'])))

    with open("kitabxana_people_20261129.csv", "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            cur.execute("""
                INSERT INTO dim_person (person_id, name, branch, plan, valid_from, valid_to, is_current)
                VALUES (%s, %s, %s, %s, '2026-01-01', NULL, TRUE);
            """, (int(row['person_id']), row['name'], row['branch'], row['plan']))

    with open("kitabxana_changes_20261129.csv", "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            p_id = int(row['person_id'])
            dt = row['changed_at']
            new_b = row['new_branch']
            new_p = row['new_plan']

            cur.execute("""
                UPDATE dim_person
                SET valid_to = %s, is_current = FALSE
                WHERE person_id = %s AND is_current = TRUE;
            """, (dt, p_id))

            cur.execute("SELECT name FROM dim_person WHERE person_id = %s LIMIT 1;", (p_id,))
            p_name = cur.fetchone()[0]

            cur.execute("""
                INSERT INTO dim_person (person_id, name, branch, plan, valid_from, valid_to, is_current)
                VALUES (%s, %s, %s, %s, %s, NULL, TRUE);
            """, (p_id, p_name, new_b, new_p, dt))

    with open("kitabxana_events_20261129.csv", "r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            p_id = int(row['person_id'])
            e_date = row['event_date']
            cur.execute("""
                SELECT person_key FROM dim_person
                WHERE person_id = %s AND valid_from <= %s AND (valid_to IS NULL OR valid_to > %s);
            """, (p_id, e_date, e_date))
            res = cur.fetchone()
            p_key = res[0] if res else None

            if p_key:
                cur.execute("""
                    INSERT INTO fact_events (event_id, person_key, item_id, branch, event_date, quantity)
                    VALUES (%s, %s, %s, %s, %s, %s) ON CONFLICT (event_id) DO NOTHING;
                """, (int(row['event_id']), p_key, int(row['item_id']), row['branch'], e_date, int(row['quantity'])))

    conn.commit()
    cur.close()
    conn.close()
    print("Məlumatlar uğurla yükləndi!")

if __name__ == "__main__":
    load_all()
