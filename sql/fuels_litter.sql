SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       fa.Transect,
       fa.SampLoc,
       fa.LittDep,
       fa.DuffDep,
       fa.Offset,
       fa.Comment,
       CONCAT(
        CASE
            WHEN (fa.SampLoc <> 45 AND fa.SampLoc <> 75 AND fa.Offset = FALSE) THEN
                'Check Sample Location, '
       END,
       CASE
           WHEN fa.LittDep > 8 THEN
                'Check Litter Depth, '
       END,
       CASE
           WHEN fa.DuffDep > 8 THEN
                'Check Duff Depth, '
       END,
       CASE
           WHEN fa.LittDep IS NULL THEN
                'Missing Litter Depth, '
       END,
       CASE
           WHEN fa.DuffDep IS NULL THEN
                'Missing Duff Depth, '
       END,
       CASE
           WHEN (SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.SampLoc, fa2.Transect)
                 FROM fuel_attr fa2
                 WHERE fa.EventID=fa2.EventID
                   AND fa.SampLoc=fa2.SampLoc
                   AND fa.Transect=fa2.Transect) > 1 THEN
                'Multiple measures at same location, '
       END,
       CASE
           WHEN (SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.Transect)
                 FROM fuel_attr fa2
                 WHERE fa.EventID=fa2.EventID
                   AND fa.Transect=fa2.Transect) > 2 THEN
                'Too many measurements on transect, '
       END
       ) Errors
FROM fuel_attr fa
    LEFT JOIN event e ON e.SampleEvent_GUID = fa.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE (fa.SampLoc <> 45 AND fa.SampLoc <> 75 AND fa.Offset = FALSE)
OR (fa.LittDep > 8)
OR (fa.DuffDep > 8)
OR (fa.LittDep IS NULL)
OR (fa.DuffDep IS NULL)
OR ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.SampLoc, fa2.Transect)
                 FROM fuel_attr fa2
                 WHERE fa.EventID=fa2.EventID
                   AND fa.SampLoc=fa2.SampLoc
                   AND fa.Transect=fa2.Transect) > 1)
OR ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.Transect)
                 FROM fuel_attr fa2
                 WHERE fa.EventID=fa2.EventID
                   AND fa.Transect=fa2.Transect) > 2)