SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       fa.Transect,
       fa.LogNum,
       fa.Dia,
       fa.DecayCl,
       fa.Comment,
       fs.Visited,
       fs.TranLen,
       CONCAT(
        CASE
            WHEN fs.TranLen <> 60 THEN
                'Check 1000Hr Transect length, '
       END,
       CASE
           WHEN fa.Dia < 3 THEN
                'Check Diameter: must be >=3in diameter, '
       END,
       CASE
           WHEN fa.DecayCl IS NULL THEN
                'Missing decay class, '
       END
       ) Errors
FROM fuel_attr fa
    LEFT JOIN fuel_samp fs ON fs.SampleData_SampleEvent_GUID=fa.SampleData_SampleEvent_GUID
    LEFT JOIN event e ON e.SampleEvent_GUID = fa.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE (fs.TranLen <> 60)
    OR (fa.Dia < 3)
    OR (fa.DecayCl IS NULL)