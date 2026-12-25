-- Use valid IDs in the current database. The insert and trigger updates commit together.
BEGIN IMMEDIATE;
INSERT INTO Distribution(RequestID,VolunteerID,Quantity) VALUES(1,1,1);
COMMIT;

-- To Demonstrate rollback. with evidence.
BEGIN IMMEDIATE;
INSERT INTO Distribution(RequestID,VolunteerID,Quantity) VALUES(5,1,1);
ROLLBACK;
