# Cyclistic Findings and Recommendations

This draft summarizes the main takeaways from the cleaned Cyclistic trip data, summary tables, and visualizations.

## Key Findings

1. **Casual riders take longer trips than annual members.**  
   Casual riders average 22.19 minutes per ride, compared with 12.51 minutes for annual members. This suggests casual riders use Cyclistic more for longer leisure-style trips, while members use the service more efficiently or for shorter point-to-point travel.

2. **Annual members account for the majority of rides.**  
   Annual members generated 4,202,506 rides versus 2,408,718 rides for casual riders. This confirms that members are the larger active customer group, even though casual riders still represent a substantial conversion opportunity.

3. **Casual riders and members ride on different days of the week.**  
   Casual riders peak on Saturday, while annual members peak on Tuesday. The weekend concentration for casual riders points to recreational use, while the weekday pattern for members is more consistent with routine travel or commuting.

4. **Both rider groups show strong seasonality.**  
   Casual rider usage peaks in August 2025 and is lowest in January 2026. Annual member usage peaks in June 2026 and is lowest in December 2025. This indicates that weather and season strongly shape demand for both groups.

5. **Both groups ride most often in the late afternoon.**  
   Rides for both casual riders and annual members peak at 5 PM. This shared peak suggests an after-work or end-of-day usage pattern, especially for members, and a high-traffic time for rider engagement.

6. **Electric bikes dominate for both rider segments.**  
   Casual riders use electric bikes for 69.1% of rides, while annual members use electric bikes for 66.0% of rides. The bike mix is similar across segments, so bike type preference alone is not enough to explain membership behavior.

## Top 3 Business Recommendations

1. **Target casual riders with weekend-focused membership messaging.**  
   Casual usage is concentrated on Saturdays and longer rides, so conversion campaigns should run around weekends and emphasize benefits that match leisure riders, such as predictable pricing, flexibility, and easier access to electric bikes.

2. **Promote membership around commute-like usage windows.**  
   Because both rider groups peak at 5 PM and members ride heavily on weekdays, Cyclistic should position membership as the better option for repeat after-work travel. Messaging should highlight convenience, time savings, and lower per-ride cost for frequent riders.

3. **Create a trial-to-membership pathway for high-frequency casual riders.**  
   Casual riders already show clear engagement with Cyclistic, especially in the warmer months. A limited-time membership offer, ride-credit promotion, or “first month discount” could help convert riders who already use the service often enough to benefit from an annual plan.

## Limitations of the Analysis

- The cleaned dataset is observational, so the analysis can identify patterns but cannot prove why riders choose one plan over another.
- The trip data does not include customer demographics, trip purpose, income, or location-based household information, so the analysis cannot segment riders by personal characteristics.
- Weather, special events, station outages, pricing changes, and marketing exposure are not included, even though they may influence ride behavior.
- The analysis uses trip-level records only, so it cannot determine whether the same casual rider appears repeatedly across the dataset.
- The cleaning process removed only a small number of invalid records, but any missing station or coordinate fields still limit the depth of location-based interpretation.
- Seasonal comparisons are influenced by the exact months available in the dataset, so findings should be framed as patterns observed in the available one-year window rather than universal long-term behavior.

## Bottom Line

Casual riders appear to use Cyclistic more as a leisure and weekend service, while annual members show stronger weekday and repeat-use behavior. The strongest conversion opportunities are likely to come from casual riders who already ride often, ride in the evening or on weekends, and may benefit from the convenience and cost predictability of membership.
