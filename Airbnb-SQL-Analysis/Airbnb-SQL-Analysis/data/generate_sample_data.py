"""Generates a synthetic sample dataset that mirrors the Inside Airbnb `listings.csv` schema.
Deliberately includes dirty rows (duplicates, zero prices, outliers, nulls, blanks)
so the cleaning script in sql/01_create_and_clean.sql has real work to do.
Swap in a real city file from http://insideairbnb.com/get-the-data/ for real insights."""
import numpy as np, pandas as pd

rng = np.random.default_rng(42)
N = 6000
geo = {
 "Manhattan":     (0.30, 1.00, ["Midtown","Harlem","East Village","Upper West Side","Chelsea","SoHo","Upper East Side","Lower East Side"]),
 "Brooklyn":      (0.38, 0.72, ["Williamsburg","Bedford-Stuyvesant","Bushwick","Crown Heights","Greenpoint","Park Slope","Flatbush"]),
 "Queens":        (0.20, 0.55, ["Astoria","Long Island City","Flushing","Ridgewood","Jamaica","Sunnyside"]),
 "Bronx":         (0.08, 0.45, ["Mott Haven","Fordham","Kingsbridge","Concourse","Riverdale"]),
 "Staten Island": (0.04, 0.50, ["St. George","Tompkinsville","Great Kills","New Springville"]),
}
boros = list(geo)
b = rng.choice(boros, N, p=[geo[x][0] for x in boros])
nb = np.array([rng.choice(geo[x][2]) for x in b])
room = rng.choice(["Entire home/apt","Private room","Shared room","Hotel room"], N, p=[0.52,0.40,0.04,0.04])
rbase = {"Entire home/apt":150,"Private room":70,"Shared room":45,"Hotel room":210}
bmult = np.array([geo[x][1] for x in b])
nb_mult = {n: rng.uniform(0.85,1.25) for n in set(nb)}
price = np.array([rbase[r] for r in room]) * (0.55+0.6*bmult) * np.array([nb_mult[n] for n in nb]) * rng.lognormal(0,0.38,N)
price = price.round()

# hosts: heavy-tailed listing counts
n_hosts = 3800
w = rng.pareto(1.6, n_hosts) + 1
host_id = rng.choice(np.arange(10000, 10000+n_hosts), N, p=w/w.sum())
first = ["Anna","Ben","Carlos","Dina","Eli","Fatima","Gabe","Hana","Ivan","Jia","Kofi","Lena","Mo","Nia","Omar","Priya"]
host_name = {h: first[h % len(first)] for h in np.unique(host_id)}

df = pd.DataFrame({
 "id": np.arange(1, N+1),
 "name": [f"{r.split('/')[0]} in {n}" for r, n in zip(room, nb)],
 "host_id": host_id,
 "host_name": [host_name[h] for h in host_id],
 "neighbourhood_group": b, "neighbourhood": nb,
 "latitude": (40.55 + rng.random(N)*0.3).round(5),
 "longitude": (-74.2 + rng.random(N)*0.35).round(5),
 "room_type": room, "price": price,
 "minimum_nights": rng.choice([1,2,3,5,7,14,30,60,90], N, p=[.30,.22,.15,.08,.07,.04,.08,.04,.02]),
 "number_of_reviews": rng.negative_binomial(1, 0.03, N),
})
df["last_review"] = pd.to_datetime("2025-12-31") - pd.to_timedelta(rng.integers(0, 1200, N), unit="D")
df["reviews_per_month"] = (df.number_of_reviews / rng.uniform(6, 60, N)).round(2)
df.loc[df.number_of_reviews == 0, ["last_review", "reviews_per_month"]] = None
df["last_review"] = pd.to_datetime(df["last_review"]).dt.strftime("%Y-%m-%d")
df["calculated_host_listings_count"] = df.groupby("host_id")["id"].transform("count")
avail = np.where(rng.random(N) < 0.22, 0, rng.integers(1, 366, N))
df["availability_365"] = avail

# inject dirt
df.loc[rng.choice(N, 55, replace=False), "price"] = 0
df.loc[rng.choice(N, 12, replace=False), "price"] = rng.choice([10000, 12500, 25000, 99999], 12)
df.loc[rng.choice(N, 90, replace=False), "name"] = None
df.loc[rng.choice(N, 40, replace=False), "name"] = "   "
df.loc[rng.choice(N, 120, replace=False), "host_name"] = df["host_name"] + " "
df.loc[rng.choice(N, 15, replace=False), "neighbourhood_group"] = None
dups = df.sample(110, random_state=1)
df = pd.concat([df, dups], ignore_index=True).sample(frac=1, random_state=7).reset_index(drop=True)
df.to_csv("data/listings_raw.csv", index=False)
print("rows:", len(df))
