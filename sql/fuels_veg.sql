SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       fa.Transect,
       fa.SampLoc,
       fa.Item,
       fa.Cover,
       fa.Height,
       fa.OffSet,
       fa.Comment,
       fs.Visited,
       CONCAT(
        CASE
            WHEN (fa.Cover = 0 AND fa.Height IS NOT NULL) THEN
                'Check height, '
       END,
        CASE
            WHEN (fa.SampLoc <> 45 AND fa.SampLoc <> 75 AND fa.OffSet = FALSE) THEN
                'Check Sample Location, '
       END,
        CASE
            WHEN (fa.Cover > 0 AND fa.Height IS NULL) THEN
                'Missing height, '
       END,
       CASE
           WHEN (fa.Cover IS NULL AND fs.Visited IS NOT NULL) THEN
                'Missing percent cover, '
       END,
       CASE
           WHEN (fa.Cover NOT IN (0, 0.5, 3, 10, 20, 30, 40, 50, 60, 70, 80, 90, 98)) THEN
                'Check cover: incorrect value'
       END,
       CASE
           WHEN ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.Transect, fa2.SampLoc)
                  FROM fuel_attr fa2
                  WHERE fa.EventID=fa2.EventID
                    AND fa.Transect=fa2.Transect
                    AND fa.SampLoc=fa2.SampLoc) > 4) THEN
                'Too many measures at sample location'
       END,
       CASE
           WHEN ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.Transect, fa2.SampLoc, fa2.Item)
                  FROM fuel_attr fa2
                  WHERE fa.EventID=fa2.EventID
                    AND fa.Transect=fa2.Transect
                    AND fa.SampLoc=fa2.SampLoc
                    AND fa.Item=fa2.Item) > 1) THEN
                'Too many measures for veg type at sample location'
       END
       ) Errors
FROM fuel_attr fa
    LEFT JOIN fuel_samp fs ON fs.SampleData_SampleEvent_GUID=fa.SampleData_SampleEvent_GUID
    LEFT JOIN event e ON e.SampleEvent_GUID = fa.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE (fa.Cover = 0 AND fa.Height IS NOT NULL)
    OR (fa.SampLoc <> 45 AND fa.SampLoc <> 75 AND fa.OffSet = FALSE)
    OR (fa.Cover > 0 AND fa.Height IS NULL)
    OR (fa.Cover IS NULL AND fs.Visited IS NOT NULL)
    OR (fa.Cover NOT IN (0, 0.5, 3, 10, 20, 30, 40, 50, 60, 70, 80, 90, 98))
    OR ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.Transect, fa2.SampLoc)
                  FROM fuel_attr fa2
                  WHERE fa.EventID=fa2.EventID
                    AND fa.Transect=fa2.Transect
                    AND fa.SampLoc=fa2.SampLoc) > 4)
    OR ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY fa2.EventID, fa2.Transect, fa2.SampLoc, fa2.Item)
                  FROM fuel_attr fa2
                  WHERE fa.EventID=fa2.EventID
                    AND fa.Transect=fa2.Transect
                    AND fa.SampLoc=fa2.SampLoc
                    AND fa.Item=fa2.Item) > 1)