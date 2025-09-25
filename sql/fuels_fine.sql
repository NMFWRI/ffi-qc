SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       fa.Transect,
       fa.OneHr,
       fa.TenHr,
       fa.HunHr,
       fa.Azimuth,
       fs.OneHrTranLen,
       fs.TenHrTranLen,
       fs.HunHrTranLen,
       fa.Comment,
       fs.Visited,
       CONCAT(
        CASE
            WHEN (fs.OneHrTranLen <> 6) THEN
                'Check 1Hr Transect Length, '
       END,
        CASE
            WHEN (fs.TenHrTranLen <> 6) THEN
                'Check 10Hr Transect Length, '
       END,
        CASE
            WHEN (fs.HunHrTranLen <> 35) THEN
                'Check 100Hr Transect Length, '
       END,
        CASE
            WHEN (fa.OneHr > 100) THEN
                'Check 1Hr Count, '
       END,
        CASE
            WHEN (fa.TenHr > 100) THEN
                'Check 10Hr Count, '
       END,
        CASE
            WHEN (fa.HunHr > 50) THEN
                'Check 100Hr Count, '
       END,
       CASE
           WHEN (fa.Azimuth IS NULL) THEN
                'Missing azimuth, '
        END
       ) Errors
FROM fuel_attr fa
    LEFT JOIN fuel_samp fs ON fs.SampleData_SampleEvent_GUID=fa.SampleData_SampleEvent_GUID
    LEFT JOIN event e ON e.SampleEvent_GUID = fa.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE (fs.OneHrTranLen <> 6)
    OR (fs.TenHrTranLen <> 6)
    OR (fs.HunHrTranLen <> 35)
    OR (fa.OneHr > 100)
    OR (fa.TenHr > 100)
    OR (fa.HunHr > 50)
    OR (fa.Azimuth IS NULL)