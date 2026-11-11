# Power BI Dashboard

`airbnb_dashboard.pbix` is **not** included in this repo yet (a .pbix can only be authored in Power BI Desktop).
`dashboard_preview.png` is a mock-up rendered from the SQL views to show the intended layout. Replace it with a real screenshot after you build the report.

## Build in ~15 minutes
1. Power BI Desktop → **Get Data** → connect to your database (or import the CSV exports of the views).
2. Load: `v_borough_summary`, `v_room_type_performance`, `v_neighbourhood_ranking`, `v_host_summary`, `v_listing_quality`, and `listings`.
3. Build the visuals:
   - **Cards:** Total Listings, Total Hosts, Avg Price, Est. Revenue
   - **Bar:** Listings by borough · **Bar:** Avg price by borough
   - **Donut:** Room type mix · **Column:** Revenue proxy by borough
   - **Bar:** Listing performance tiers · **Map:** latitude/longitude coloured by price category
   - **Slicers:** Borough, Room type, Price category
4. Save as `airbnb_dashboard.pbix` in this folder and export a PNG over `dashboard_preview.png`.

## DAX measures
```DAX
Total Listings = COUNTROWS(listings)
Total Hosts    = DISTINCTCOUNT(listings[host_id])
Avg Price      = AVERAGE(listings[price])
Median Price   = MEDIAN(listings[price])
Est Revenue    = SUMX(listings, listings[price] * (365 - listings[availability_365]))
Commercial Host Share % =
DIVIDE(
    CALCULATE(SUM(v_host_summary[listings]), v_host_summary[host_type] = "Commercial (10+)"),
    SUM(v_host_summary[listings])
)
```
