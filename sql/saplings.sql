SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       sa.SizeClDia,
       sa.Species,
       sa.Status,
       sa.Count,
       ss.MacroPlotSize,
       CONCAT(
       CASE
           WHEN (sa.SizeClDia IS NOT NULL AND sa.Status IS NULL) THEN
                'Check sapling status, '
        END,
        CASE
            WHEN (ss.MacroPlotSize <> 0.01) THEN
                'Check macro plot size, '
        END,
        CASE
            WHEN (
                (SELECT DISTINCT COUNT(*) OVER (PARTITION BY sa2.SampleData_SampleEvent_GUID, sa2.SizeClDia, sa2.Species, sa2.Status)
                 FROM sap_attr sa2
                 WHERE sa2.SampleData_SampleEvent_GUID=sa.SampleData_SampleEvent_GUID) > 1
                ) THEN
                    'Check for duplicate Event/Species/Status/SizeCl counts, '
        END
       ) Errors
FROM sap_attr sa
    LEFT JOIN event e ON e.SampleEvent_GUID = sa.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
    LEFT JOIN sap_samp ss ON ss.SampleData_SampleEvent_GUID=sa.SampleData_SampleEvent_GUID
WHERE
    (sa.SizeClDia IS NOT NULL AND sa.Status IS NULL)
    OR (ss.MacroPlotSize <> 0.01)
    OR ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY sa2.SampleData_SampleEvent_GUID, sa2.SizeClDia, sa2.Species, sa2.Status)
                 FROM sap_attr sa2
                 WHERE sa2.SampleData_SampleEvent_GUID=sa.SampleData_SampleEvent_GUID) > 1)