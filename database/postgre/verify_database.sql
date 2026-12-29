-- Row counts for all eight required tables.
--RUN SEPARATELY IN SUPABASE

SELECT 'Community' AS TableName, COUNT(*) AS RowCount FROM Community
UNION ALL
SELECT 'Shelter', COUNT(*) FROM Shelter
UNION ALL
SELECT 'Household', COUNT(*) FROM Household
UNION ALL
SELECT 'Volunteer', COUNT(*) FROM Volunteer
UNION ALL
SELECT 'Inventory', COUNT(*) FROM Inventory
UNION ALL
SELECT 'Donation', COUNT(*) FROM Donation
UNION ALL
SELECT 'Request', COUNT(*) FROM Request
UNION ALL
SELECT 'Distribution', COUNT(*) FROM Distribution
ORDER BY TableName;

-- Confirm views exist.
SELECT table_name
FROM information_schema.views
WHERE table_schema = 'public'
  AND table_name IN ('vw_low_stock_inventory', 'vw_outstanding_requests')
ORDER BY table_name;

-- Confirm trigger names.
SELECT event_object_table AS TableName, trigger_name
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;

-- Check for requests marked fulfilled without a complete distribution.
SELECT r.RequestID, r.QuantityRequested,
       COALESCE(SUM(d.Quantity), 0) AS TotalDistributed
FROM Request r
LEFT JOIN Distribution d ON d.RequestID = r.RequestID
WHERE r.Status = 'Fulfilled'
GROUP BY r.RequestID, r.QuantityRequested
HAVING COALESCE(SUM(d.Quantity), 0) < r.QuantityRequested;

-- Donations or distributions by the wrong volunteer. Expect no rows.
SELECT 'Donation' AS record, d.DonationID AS id
FROM Donation d
JOIN Inventory i ON i.InventoryID = d.InventoryID
JOIN Volunteer v ON v.VolunteerID = d.VolunteerID
WHERE v.ShelterID <> i.ShelterID OR v.Role <> 'Warehouse' OR NOT v.isActive
UNION ALL
SELECT 'Distribution', d.DistributionID
FROM Distribution d
JOIN Request r ON r.RequestID = d.RequestID
JOIN Inventory i ON i.InventoryID = r.InventoryID
JOIN Volunteer v ON v.VolunteerID = d.VolunteerID
WHERE v.ShelterID <> i.ShelterID OR v.Role <> 'Field' OR NOT v.isActive;
