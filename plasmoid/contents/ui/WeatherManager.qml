import QtQuick

Item {
    id: weatherRoot

    property bool weatherEnabled: true
    property double latitude: 51.51
    property double longitude: -0.13

    // Reactive weather state
    property int cloudCover: 30       // 0 - 100%
    property double windSpeed: 8.0    // km/h
    property int weatherCode: 0
    property bool isRaining: false
    property bool isSnowing: false
    property bool isLoaded: false

    function refresh() {
        if (!weatherEnabled) return;
        
        var url = "https://api.open-meteo.com/v1/forecast?latitude=" + latitude 
                + "&longitude=" + longitude 
                + "&current=cloud_cover,weather_code,wind_speed_10m,precipitation";

        var xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.timeout = 8000;
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText);
                        if (data && data.current) {
                            var cur = data.current;
                            weatherRoot.cloudCover = Math.round(cur.cloud_cover !== undefined ? cur.cloud_cover : 30);
                            weatherRoot.windSpeed = cur.wind_speed_10m !== undefined ? cur.wind_speed_10m : 8.0;
                            weatherRoot.weatherCode = cur.weather_code !== undefined ? cur.weather_code : 0;
                            
                            // WMO codes: 51-67 = drizzle/rain, 80-82 = rain showers, 95-99 = thunderstorm
                            var code = weatherRoot.weatherCode;
                            weatherRoot.isRaining = (code >= 51 && code <= 67) || (code >= 80 && code <= 82) || (code >= 95);
                            // 71-77 = snowfall, 85-86 = snow showers
                            weatherRoot.isSnowing = (code >= 71 && code <= 77) || (code >= 85 && code <= 86);
                            weatherRoot.isLoaded = true;
                            // console.log("SolarShift Weather synced: CloudCover=" + weatherRoot.cloudCover + "%, Wind=" + weatherRoot.windSpeed + "km/h");
                        }
                    } catch (e) {
                        // console.log("Weather JSON parse error: " + e);
                    }
                }
            }
        };
        xhr.send();
    }

    Timer {
        id: updateTimer
        interval: 20 * 60 * 1000 // 20 minutes
        repeat: true
        running: weatherRoot.weatherEnabled
        onTriggered: weatherRoot.refresh()
    }

    Component.onCompleted: {
        refresh();
    }
}
