# Analysis 1: Broad study across both Palestinian territories

## Goals

* Provide a sense of the scale of the violence throughout the period. While we do want to focus on the relationship between the two regions and the different ceasefire states, it is important to provide a holistic view of the violence that has occurred in the region.

## Analysis

### Primary metrics
The analysis uses the `acled_weekly_agg` table. This table captures different numbers of events in a given admin1 region. Gaza and West Bank each have their own admin1 region, so we can clearly delineate between the violence in these two regions.  Each event entry carries `event_count`, `fatalaties`, `population_exposure`.  These are used to build the three main dimensions of the analysis:

* `fatalaties` - a likely conservative estimate. By itself, it can be very misleading
* `population_exposure` - an estimate of the number of people affected by the event. Different event types have a different exposure radius, which when combined with population data can provide the number of people affected by an event. Some events, like land seizures in the West Bank are given a very tight radius, and thus have minimal population exposure.
* `event_count` - number of events of each type. Can be combined with the other two dimensions above to derive other metrics like
  * Fatalities/event
  * Population exposure/event
  * Population exposure/fatality
  * Event composition

As far as historical metrics to visualize in a timeseries, these are the three main metrics to focus on.

### Regression models
The analysis also performs some linear regressions on fatalities and population exposure in the two theatres (Gaza and West Bank). The way this works is that for every week, it creates a curve for for one metric (eg. fatalities) for the previous 26 weeks in one theatre, and compares it to the corresponding curve in the other theatre. The regression tells you how closely those curves are coupled.  It's a way to determine the relationship between those two theatres.  

These are called `r` values. `r` near 0 suggests no relationship. When `r` is more positive, it suggests tighter coupling between the curves. When `r` is more negative, it suggests an inverse relationship between the curves.

It also does the same for population exposure. It turns out that the `r` values are pretty similar for those two metrics.

# Analysis 2: Zooming in on settler activity in the West Bank

## Defining settler activity
Because ACLED does not identify actors in the dataset, we need a reliable "proxy" that we can compose from sub event types. Those sub event types are "Looting/property destruction" and "Strategic Developments - Other". Those two sub event types are combined to form what we will call the **core proxy**"** of settler activity.

Comparing our core proxy to actor-tagged data from in OCHA (a separate UN dataset), we see a `r = 0.94` correlation. This suggests the shape of this proxy is pretty good, which is more important for this project than the exact magnitudes.

By design, these event types in ACLED carry no population exposure, which reduces the utility of the population exposure metric in this data set.

There are also "Mob violence" and "Attack" events, but these contain a mix of settler, IDF, and Palestinian-led violence. In that sense, this is a poor proxy for settler activity, but when combined with the core proxy defined above, it can provide a good metric of broad regional violence, which is referred to as **VAC** (violence, attacks, core).

When comparing the mob violence numbers to actor-tagged ACLED data, it shows that nearly all of the mob violence in 2026 can be attributed to settlers. It is unclear how useful this will be in the project.

## Defining IDF activity
IDF activity is split into two types:

* **Combat** - military activity w/ an active adversary (armed clash, air/drone strike, shelling/artillery)
* **Unilateral** - arrests, disrupted weapons use.

The IDF are the only actors in the region which have the capacity to conduct these operations, so we can be certain that they are involved in these events.

## Key takeaways
* Settler activity has been gradually ratcheting up throughout the 11 year period in this analysis. It previously peaked in Oct 2023 right at the beginning of the Gaza War, but that peak has been surpassed by Oct 2026. Every deescalation remains higher than the previous deescalation.
* Settler activity does increase at the beginning of each ceasefire period in Gaza. October is the worst month, possibly aligning with the olive harvest.
* When comparing the mob violence numbers to actor-tagged ACLED data, it shows that nearly all of the mob violence in 2026 can be attributed to settlers. This was not true in previous years, likely because Palestinian violence was also included in the totals. It is unclear how useful this will be in the project.
* Confrontational violence, where Palestinians have an organized resistance, has collapsed. This largely explains the above point - mob violence used to be mixed, but in the absense of Palestinian resistance, it largely just represents settler terrorism.
* When the activity is mostly land seizures and village raids, the fatality rate is low. When Palestinians resist in large numbers (great march of return, May 2021 war), fatality rate is high. It's also high at the beginning of the Gaza War.
* Adding the IDF proxy tells a more compelling story. The IDF works to break the back of any resistance, and once Palestinian resistance gets broken, then settler activity increases. This is described as the "handoff".

## Viz goals
* Living data. Data is updated weekly and so should the viz.
* Ground the data in historical context. The analysis defines 12 eras/windows in the West Bank. These should be used to provide the context for the event totals. It may also make sense to segment the visualization into these eras.
* Show week-level data wherever possible, and only use rollups and averages where necessary to prevent firehose or provide useful context. Show subtypes where available (actor drives the color, and different event subtypes are shades)

### Challenges
If we wish to plot our four main actor proxies (IDF combat, IDF unilateral, Settler, and Palestinian resistance), how do we share a y-axis? If the goal is to show the different types of activity relative to their own min/max as well as the other types, how can we do that?

1. Use a percent-based stacked area. Good for showing relative proportions, but appears as a single constant stream of activity. Fluctuations in the overall violence are obscured.
2. Use a single chart with min/max for each type as a dotted line. Single y-axis (easier to read). Could be too busy, and smaller volume categories get swamped.
3. Use a pseudo-small-multiples approach where each type gets its own graph with its own y-axis, but shared x axis. Hover interactions will be key here to compare time across different types. Could try to also capture total violence somehow.

If we segment by eras, do we risk losing the larger historical context?

* We could have a zoomed timeline somewhere showing the currently-focused era against the full date range.

Era-based timeseries is the likely headline viz. Supplemental viz ideas:

* Zoom in on fatalities? Need more analysis to know if there's a compelling story there.
* Calendar month analysis, and why October is the most violent month in the West Bank.
* Gaza comparison? Show what types of violence occur in the two different Palestinian regions.
* Maybe a full historical view of "Violence against civilians". Could be good to provide a full zoomed out view.
