SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       sa.SizeClHt,
       sa.Species,
       sa.Status,
       sa.Count,
       ss.MicroPlotSize,
       CONCAT(
       CASE
           WHEN (sa.SizeClHt IS NOT NULL AND sa.Status IS NULL) THEN
                'Check sapling status, '
        END,
        CASE
            WHEN (ss.MicroPlotSize <> 0.01) THEN
                'Check micro plot size, '
        END,
        CASE
            WHEN (
                (SELECT DISTINCT COUNT(*) OVER (PARTITION BY sa2.SampleData_SampleEvent_GUID, sa2.SizeClHt, sa2.Species, sa2.Status)
                 FROM seed_attr sa2
                 WHERE sa2.SampleData_SampleEvent_GUID=sa.SampleData_SampleEvent_GUID
                    AND sa2.SizeClHt=sa.SizeClHt
                    AND sa2.Species=sa.Species
                    AND sa2.Status=sa.Status) > 1
                ) THEN
                    'Check for duplicate Event/Species/Status/SizeCl counts, '
        END
       ) Errors
FROM seed_attr sa
    LEFT JOIN event e ON e.SampleEvent_GUID = sa.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
    LEFT JOIN seed_samp ss ON ss.SampleData_SampleEvent_GUID=sa.SampleData_SampleEvent_GUID
WHERE
    (sa.SizeClHt IS NOT NULL AND sa.Status IS NULL)
    OR (ss.MicroPlotSize <> 0.01)
    OR ((SELECT DISTINCT COUNT(*) OVER (PARTITION BY sa2.SampleData_SampleEvent_GUID, sa2.SizeClHt, sa2.Species, sa2.Status)
                 FROM seed_attr sa2
                 WHERE sa2.SampleData_SampleEvent_GUID=sa.SampleData_SampleEvent_GUID
                    AND sa2.SizeClHt=sa.SizeClHt
                    AND sa2.Species=sa.Species
                    AND sa2.Status=sa.Status) > 1)