SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       t.EntryTeam,
       t.FieldTeam,
       CONCAT(
               CASE
                   WHEN t.EntryTeam IS NULL or t.EntryTeam = '' THEN
                       'EntryTeam is missing, '
                   END,
               CASE
                   WHEN t.FieldTeam IS NULL or t.FieldTeam = '' THEN
                       'FieldTeam is missing, '
                   END
       ) AS Errors
FROM tree t
         RIGHT JOIN event e ON e.SampleEvent_GUID = t.SampleData_SampleEvent_GUID
         RIGHT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE t.EntryTeam IS NULL
   OR t.EntryTeam = ''
   OR t.FieldTeam IS NULL
   OR t.FieldTeam = ''