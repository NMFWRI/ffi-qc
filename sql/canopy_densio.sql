SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       ca.DenN,
       ca.DenE,
       ca.DenS,
       ca.DenW,
       ca.DotsCount,
       ca.Canopy,
       ca.Comment,
       CONCAT(
        CASE
            WHEN (ca.DenN > 24 OR ca.DenE > 24 OR ca.DenS > 24 OR ca.DenW > 24) AND ca.DotsCount = '24' THEN
                'Value exceeds 24 squares, '
       END,
       CASE
           WHEN (ca.DenN > 96 OR ca.DenE > 96 OR ca.DenS > 96 OR ca.DenW > 96) AND ca.DotsCount = '96' THEN
                'Value exceeds 96 squares, '
       END,
       CASE
           WHEN ca.Canopy <> 'Closed' THEN
                'Check canopy open/closed, '
       END
       ) Errors
FROM canopy_attr ca
    LEFT JOIN event e ON e.SampleEvent_GUID = ca.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE ((ca.DenN > 24 OR ca.DenE > 24 OR ca.DenS > 24 OR ca.DenW > 24) AND ca.DotsCount = '24')
    OR ((ca.DenN > 96 OR ca.DenE > 96 OR ca.DenS > 96 OR ca.DenW > 96) AND ca.DotsCount = '96')
    OR (ca.Canopy <> 'Closed')