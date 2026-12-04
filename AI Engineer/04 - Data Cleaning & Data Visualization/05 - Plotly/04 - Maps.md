# Maps

*AI Engineer › Data Cleaning & Data Visualization › Plotly* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/data-visualization/maps

The previous lesson covered 3D plots adding a third dimension to explore data. This lesson covers maps that place data points directly onto a real geographic background making regional patterns visible at a glance.

![Rows with latitude and longitude values map placing each row at its real location resulting in geographic patterns visible on an actual map](../images/maps/1785929750343-444812095.png)

*This is exactly what a map chart does: turning rows of location data into points placed on a real geographic background.*

---

## 1. Introduction

### 1.1 What is it?

A map chart plots rows with latitude and longitude values as points on a real geographic background often sizing or coloring each point by a metric like sales or demand.

### 1.2 Why does it exist?

A map chart exists because location data plotted on abstract x and y axes loses its geographic meaning. Placing it on a real map makes regional patterns and hotspots immediately visible.

### 1.3 Why should you learn it?

This builds directly on the scatter plot covered in the Matplotlib module replacing abstract axes with a real geographic background. Location columns are common in Indian product data such as delivery pincodes and store addresses and city level sales. Knowing which map type to pick and how to check coordinates saves a lot of wrong conclusions.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A weather forecast shown as a table of city names and temperatures is harder to scan than the same data shown on a colored map of the region. A map chart gives location data that same immediately readable geographic view.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A delivery company plotted order locations on a plain scatter plot with abstract axes and no one could tell which real neighborhoods had the most orders. A map chart placed the same points on an actual city map instantly showing which neighborhoods needed more delivery staff.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> The scatter plot covered in the Matplotlib module plots points on abstract axes. A map chart replaces those axes with real geography useful whenever a dataset's locations carry real-world meaning.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Latitude and longitude | The coordinates identifying a location on Earth. Latitude runs from minus 90 to 90 and longitude from minus 180 to 180 |
| Choropleth | A map coloring whole regions like states by a metric instead of individual points |
| Marker | A single point placed on the map at a specific location |
| Bubble map | A marker map where the size of each marker shows a metric |
| Tile map | A map built from street level image tiles such as OpenStreetMap that you can zoom down to a single road |
| GeoJSON | A JSON format that stores the boundary shapes of regions such as Indian states for a choropleth |

### 3.2 Fundamental principles

A plain scatter plot covered earlier places points on abstract x and y axes. A map instead places points on a real geographic background.

Plotly Express gives three families of map. scatter_geo and choropleth draw on an outline map of countries and coastlines with a chosen projection. They suit country or world views. scatter_map and choropleth_map draw on zoomable street tiles and suit city level data. Older code uses scatter_mapbox and choropleth_mapbox. Those were deprecated in Plotly 6 and are no longer available in recent releases. The map versions replace them and use the free MapLibre library so no access token is needed.

![A plain scatter plot covered earlier placing points on abstract x and y axes compared with map placing points on a real geographic background](../images/maps/1785929752154-456665611.png)

*This comparison shows exactly what a map adds: real geographic context instead of abstract axis positions.*

### 3.3 Important components

- Latitude and longitude giving each row its real-world location.
- Markers showing individual locations as points on the map.
- Choropleth shading coloring whole regions by a metric instead of individual points.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take rows with latitude and longitude columns.
> - Plot each row as a point on a geographic background.
> - Size or color points by a metric like sales or demand.
> - The viewer zooms and pans across the real map.
> - Geographic patterns and hotspots become visible directly.

### 4.2 Internal processing

Plotly turns each latitude and longitude pair into a screen position using a map projection. A projection is the maths that flattens the round Earth onto a flat screen. For outline maps the country shapes are loaded by plotly.js when the page opens. For tile maps the browser downloads small square image tiles for the area and zoom level on screen. Marker size and colour are then mapped from your metric just as in a normal scatter plot. For a choropleth each row's location code is matched to a region shape and that shape is filled with a colour.

![Taking rows with latitude and longitude columns plotting each row as a point on a geographic background sizing or coloring points by a metric like sales or demand viewer zooming and panning across the real map geographic patterns and hotspots visible directly](../images/maps/1785929753683-166382573.png)

*This flow is exactly the practical process behind building a map chart from location data.*

### 4.3 Data flow

Data flows from rows with coordinates or region codes into a geo trace or map trace. The trace is drawn on a base map that the browser fetches at view time so an offline viewer may see points without a background. The reasons to use a map over a plain scatter plot follow from this: it shows real geographic context instead of abstract axes and it reveals regional patterns like hotspots directly and it is familiar to any viewer without extra explanation.

![Why use a map over a plain scatter plot including showing real geographic context instead of abstract axes revealing regional patterns like hotspots directly and being familiar to any viewer without extra explanation](../images/maps/1785929755399-369321824.png)

*Recognizing these benefits together is exactly what a developer needs to see why a map chart communicates location data so naturally.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Location data needing geographic context for analysis has rows plotted as points on a real geographic background. Points are sized or colored by a chosen metric like sales or demand making regional patterns and hotspots visible directly on the map.

![Location data needing geographic context for analysis rows plotted as points on a real geographic background points sized or colored by a chosen metric like sales or demand regional patterns and hotspots visible directly on the map](../images/maps/1785929756933-851143084.png)

*This end-to-end view is exactly how a map chart fits into a real analysis of location-based data.*

### 5.2 Component interaction

- The next lesson covers animations showing how data changes over time frame by frame.
- This builds directly on the scatter plot covered in the Matplotlib module.
- It also connects to any dataset with a location column like the customer or delivery data used in earlier examples throughout this category.

### 5.3 Scalability considerations

A map chart scales well to thousands of points with clustering though plotting every point individually at a very large scale can slow rendering.

### 5.4 Where it fits in production

Production dashboards use map charts wherever a dataset's location genuinely matters like delivery operations retail footprint or regional demand analysis.

---

## 6. Examples

### 6.1 Beginner example

Plotting six metro cities as markers on an outline map. fitbounds set to locations zooms the map to the points so India fills the view instead of the whole world.

```python
import pandas as pd
import plotly.express as px

cities = pd.DataFrame({
    "city": ["Mumbai", "Delhi", "Bengaluru", "Chennai", "Kolkata", "Hyderabad"],
    "latitude": [19.076, 28.7041, 12.9716, 13.0827, 22.5726, 17.385],
    "longitude": [72.8777, 77.1025, 77.5946, 80.2707, 88.3639, 78.4867],
})

figure = px.scatter_geo(cities, lat="latitude", lon="longitude", hover_name="city",
                        title="Metro cities")
figure.update_geos(fitbounds="locations", showcountries=True)
figure.write_html("metro_cities.html", include_plotlyjs="cdn")

print("Trace type:", figure.data[0].type)
print("Points:", len(figure.data[0].lat))
print("Fit bounds:", figure.layout.geo.fitbounds)

# Output
# Trace type: scattergeo
# Points: 6
# Fit bounds: locations
```

Open the HTML file and hover any dot to see the city name from hover_name. Without fitbounds the six dots would sit in a small corner of a world map.

### 6.2 Intermediate example

Sizing map markers by order volume on a zoomable street map of Mumbai. scatter_map uses tile maps so you can zoom into a single area. size_max caps the largest bubble so it does not cover its neighbours.

```python
import pandas as pd
import plotly.express as px

orders = pd.DataFrame({
    "area": ["Andheri", "Bandra", "Powai", "Dadar", "Thane", "Colaba"],
    "latitude": [19.1197, 19.0596, 19.1176, 19.0178, 19.2183, 18.9067],
    "longitude": [72.8468, 72.8295, 72.9060, 72.8478, 72.9781, 72.8147],
    "orders": [820, 640, 410, 530, 300, 150],
})

figure = px.scatter_map(
    orders, lat="latitude", lon="longitude", size="orders", color="orders",
    hover_name="area", color_continuous_scale="Reds", size_max=30, zoom=10,
    title="Daily orders by area in Mumbai",
)
figure.write_html("mumbai_orders.html", include_plotlyjs="cdn")

print("Trace type:", figure.data[0].type)
print(orders.sort_values("orders", ascending=False).head(3)[["area", "orders"]].to_string(index=False))

# Output
# Trace type: scattermap
#    area  orders
# Andheri     820
#  Bandra     640
#   Dadar     530
```

The biggest and darkest bubbles sit in Andheri and Bandra. For whole regions such as countries a choropleth is the better choice. Plotly knows country shapes by their three letter ISO codes so no extra file is needed.

```python
import pandas as pd
import plotly.express as px

usage = pd.DataFrame({
    "iso_code": ["IND", "USA", "BRA", "IDN", "NGA", "DEU"],
    "country": ["India", "United States", "Brazil", "Indonesia", "Nigeria", "Germany"],
    "users_millions": [120, 85, 40, 35, 20, 15],
})

figure = px.choropleth(usage, locations="iso_code", color="users_millions",
                       hover_name="country", color_continuous_scale="Blues",
                       title="App users by country in millions")
figure.write_html("users_choropleth.html", include_plotlyjs="cdn")

print("Trace type:", figure.data[0].type)
print("Countries coloured:", list(figure.data[0].locations))

# Output
# Trace type: choropleth
# Countries coloured: ['IND', 'USA', 'BRA', 'IDN', 'NGA', 'DEU']
```

For Indian states or districts you pass a GeoJSON file of boundaries with the geojson parameter and set featureidkey to the property that matches your state column.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A logistics team builds a live map chart of delivery locations sized by order volume immediately spotting an underserved neighborhood cluster that a plain table of addresses would never have revealed as clearly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a simplified illustration of building an interactive map chart with Plotly.

```python
import plotly.express as px
import pandas as pd

# A simplified illustration of an interactive map chart

def build_map_chart(df):
    figure = px.scatter_geo(
        df, lat="latitude", lon="longitude", size="orders", color="orders",
        hover_name="city",
    )
    figure.update_geos(fitbounds="locations", showcountries=True)
    return figure

if __name__ == "__main__":
    data = pd.DataFrame({
        "city": ["Mumbai", "Delhi", "Bengaluru"],
        "latitude": [19.076, 28.7041, 12.9716],
        "longitude": [72.8777, 77.1025, 77.5946],
        "orders": [500, 650, 420],
    })

    figure = build_map_chart(data)
    figure.write_html("map_chart.html")
    print("Marker sizes:", figure.data[0].marker.size.tolist())
    print("Map chart saved as HTML, showing order volume by city location.")

# Output
# Marker sizes: [500, 650, 420]
# Map chart saved as HTML, showing order volume by city location.
```

### 7.2 Code explanation

- scatter_geo places each row on a real geographic map using its latitude and longitude.
- The size and color parameters both reflect order volume making high-demand cities stand out visually. The printed marker sizes are the raw order counts which Plotly scales to pixel sizes.
- update_geos with fitbounds zooms to the three cities and showcountries draws country borders.
- Running this file produces an HTML map a reader can zoom and pan in a browser.

### 7.3 Best coding practices

- Verify latitude and longitude values are valid and correctly paired before plotting them.
- Use hover_name or a similar label so a viewer can identify each point without guessing from position alone.
- Pick the map type by question: markers for exact places and a choropleth for totals per region.

A quick check before plotting catches the most common location bugs. Every Indian location has a latitude roughly between 6 and 38 and a longitude roughly between 68 and 98. A point whose values fit the opposite way round was almost surely swapped.

```python
import pandas as pd

rows = pd.DataFrame({
    "store": ["A", "B", "C", "D"],
    "latitude": [19.076, 77.5946, 28.7041, 95.0],
    "longitude": [72.8777, 12.9716, 77.1025, 80.0],
})

valid_range = rows["latitude"].between(-90, 90) & rows["longitude"].between(-180, 180)
in_india = rows["latitude"].between(6, 38) & rows["longitude"].between(68, 98)
swapped = rows["latitude"].between(68, 98) & rows["longitude"].between(6, 38)

rows["status"] = "ok"
rows.loc[~in_india, "status"] = "outside India"
rows.loc[swapped, "status"] = "looks swapped"
rows.loc[~valid_range, "status"] = "invalid"
print(rows.to_string(index=False))

# Output
# store  latitude  longitude        status
#     A   19.0760    72.8777            ok
#     B   77.5946    12.9716 looks swapped
#     C   28.7041    77.1025            ok
#     D   95.0000    80.0000       invalid
```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Plotly providing scatter_geo and choropleth and scatter_map and choropleth_map for interactive map charts.
- Folium a library built specifically for interactive Leaflet-based maps in Python.
- GeoPandas extending pandas with geometry columns for reading shapefiles and GeoJSON and doing spatial joins.

### 8.2 Frameworks

Geographic information system tools such as QGIS handle more advanced spatial analysis while Plotly and Folium cover most everyday map charting needs.

### 8.3 Tools

kepler.gl is an open source web tool for exploring large location datasets on a map and works with Jupyter through the keplergl package.

### 8.4 When to use each

Use a map chart when a dataset's location genuinely matters to the analysis and a plain scatter plot when the axes represent something other than geography.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A map chart shows real geographic context making regional patterns immediately understandable.
- It is familiar to almost any viewer needing little explanation to read correctly.

### 9.2 Drawbacks

- A map chart needs accurate latitude and longitude data that is not always available or clean.
- A very dense map with too many overlapping points can be hard to read without clustering.

### 9.3 Trade-offs

A map chart trades the flexibility of abstract axes for the immediate familiar readability of real geography.

### 9.4 Common mistakes

- Plotting invalid or swapped latitude and longitude values placing points in the wrong location entirely.
- Overloading a map with too many overlapping points instead of clustering or aggregating by region.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice validates location data before plotting and uses clustering or region-level aggregation for very dense maps.

### 10.2 Optimization techniques

Aggregate points into regions or clusters when plotting a very large number of locations keeping the map readable and fast.

### 10.3 Performance recommendations

Add hover labels identifying each point and choose a color scale that clearly reflects the metric being shown.

---

## 11. Real Company Usage

### 11.1 kepler.gl from Uber

Uber built and open sourced kepler.gl for exploring millions of location points in the browser. It is free to use and works with large datasets that would choke a normal chart.

### 11.2 H3 hexagon grid

Uber also open sourced H3 which splits the Earth into hexagons. Teams aggregate trips or orders per hexagon and draw each hexagon as a coloured region which avoids overlapping points.

### 11.3 OpenStreetMap

OpenStreetMap is a free community built map of the world. Many tile maps including the ones Plotly and Folium can show are drawn from its data.

### 11.4 COVID-19 dashboards

The Johns Hopkins University COVID-19 dashboard showed case counts as bubbles on a world map and was followed by millions of people during 2020.

### 11.5 ISRO Bhuvan

ISRO runs Bhuvan a geoportal with satellite imagery and thematic maps of India. It shows how government data is shared through maps rather than tables.

### 11.6 Our World in Data

Our World in Data publishes most of its country level indicators as choropleth world maps that readers can hover country by country.

### 11.7 Production architecture

A typical production architecture serves map charts inside operations dashboards refreshed from a live feed of location-tagged data.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small tool generating a map chart of a few sample city locations sized by a metric.

### 12.2 Step-by-step implementation

1. Create a small sample dataset with city names latitude longitude and a numeric metric column.
2. Write a function building a map chart sizing and coloring points by that metric using Plotly.
3. Save the chart as an HTML file and explore it by zooming and panning in a browser.
4. Discuss what pattern the map reveals that a plain table of the same data would not.

### 12.3 Production-ready approach

A production-ready approach validates location data aggregates dense areas sensibly and labels points clearly for any viewer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is swapping latitude and longitude values silently placing every point in the wrong location on the map. Another is a choropleth that stays blank because the region names in your data do not match the names or codes in the GeoJSON such as Orissa against Odisha.

### 13.2 Debugging techniques

When map points appear in unexpected places check whether latitude and longitude columns were swapped or contain invalid values.

### 13.3 Monitoring

Monitor how many rows have missing or invalid location data since those rows will not appear correctly on the map. Plotly simply skips rows with missing coordinates so the chart gives no warning.

### 13.4 Logging

Log how many points were plotted versus how many rows had valid coordinates catching silent data quality issues.

### 13.5 Security

Ensure a map chart built from individual customer locations respects privacy and appropriate access controls.

### 13.6 Cost optimization

A map chart communicates regional patterns instantly reducing the need for a separate written regional breakdown.

---

## 14. Summary

### 14.1 Key takeaways

- A map chart plots location data on a real geographic background instead of abstract axes.
- Sizing or coloring points by a metric reveals regional patterns and hotspots directly.
- It needs accurate latitude and longitude data and clustering helps with very dense areas.

### 14.2 Important points to remember

- Validate location data before plotting to avoid misplaced points.
- Aggregate or cluster dense areas to keep the map readable.
- The next lesson covers animations showing how data changes over time frame by frame.

### 14.3 Quick revision

A map chart places location data on a real geographic background making regional patterns visible at a glance. The next lesson covers animations showing how data changes over time frame by frame.

