-- Disaster Relief Management System
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS Distribution;
DROP TABLE IF EXISTS Request;
DROP TABLE IF EXISTS Donation;
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS Volunteer;
DROP TABLE IF EXISTS Household;
DROP TABLE IF EXISTS Shelter;
DROP TABLE IF EXISTS Community;

CREATE TABLE Community (
    CommunityID   INTEGER PRIMARY KEY,
    CommunityName TEXT NOT NULL,
    Parish        TEXT NOT NULL,
    UNIQUE (CommunityName, Parish)
);

CREATE TABLE Shelter (
    ShelterID    INTEGER PRIMARY KEY,
    CommunityID  INTEGER NOT NULL REFERENCES Community (CommunityID),
    ShelterName  TEXT NOT NULL UNIQUE,
    Capacity     INTEGER NOT NULL CHECK (Capacity > 0),
    isOpen       INTEGER NOT NULL DEFAULT 1 CHECK (isOpen IN (0, 1))
);

CREATE TABLE Household (
    HouseholdID   INTEGER PRIMARY KEY,
    CommunityID   INTEGER NOT NULL REFERENCES Community (CommunityID),
    CaseNumber    TEXT NOT NULL UNIQUE,
    ContactName   TEXT NOT NULL,
    PhoneNumber   TEXT NOT NULL,
    StreetAddress TEXT NOT NULL,
    HouseholdSize INTEGER NOT NULL CHECK (HouseholdSize > 0),
    ConsentDate   TEXT NOT NULL,
    RegisteredOn  TEXT NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE Volunteer (
    VolunteerID INTEGER PRIMARY KEY,
    ShelterID   INTEGER NOT NULL REFERENCES Shelter (ShelterID),
    FirstName   TEXT NOT NULL,
    LastName    TEXT NOT NULL,
    Email       TEXT NOT NULL UNIQUE,
    Phone       TEXT NOT NULL,
    Role        TEXT NOT NULL DEFAULT 'Field'
        CHECK (Role IN ('Coordinator', 'Warehouse', 'Field')),
    isActive    INTEGER NOT NULL DEFAULT 1 CHECK (isActive IN (0, 1))
);

CREATE TABLE Inventory (
    InventoryID    INTEGER PRIMARY KEY,
    ShelterID      INTEGER NOT NULL REFERENCES Shelter (ShelterID),
    ItemName       TEXT NOT NULL,
    QuantityOnHand INTEGER NOT NULL DEFAULT 0 CHECK (QuantityOnHand >= 0),
    UNIQUE (ShelterID, ItemName)
);

CREATE TABLE Donation (
    DonationID  INTEGER PRIMARY KEY,
    InventoryID INTEGER NOT NULL REFERENCES Inventory (InventoryID),
    VolunteerID INTEGER NOT NULL REFERENCES Volunteer (VolunteerID),
    DonorName   TEXT NOT NULL DEFAULT 'Anonymous',
    Quantity    INTEGER NOT NULL CHECK (Quantity > 0),
    ReceivedOn  TEXT NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE Request (
    RequestID         INTEGER PRIMARY KEY,
    HouseholdID       INTEGER NOT NULL REFERENCES Household (HouseholdID),
    InventoryID       INTEGER NOT NULL REFERENCES Inventory (InventoryID),
    QuantityRequested INTEGER NOT NULL CHECK (QuantityRequested > 0),
    Urgency           TEXT NOT NULL DEFAULT 'Medium'
        CHECK (Urgency IN ('Low', 'Medium', 'High', 'Critical')),
    Status            TEXT NOT NULL DEFAULT 'Pending'
        CHECK (Status IN ('Pending', 'Fulfilled', 'Cancelled')),
    RequestedOn       TEXT NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (HouseholdID, InventoryID, RequestedOn)
);

CREATE TABLE Distribution (
    DistributionID INTEGER PRIMARY KEY,
    RequestID      INTEGER NOT NULL REFERENCES Request (RequestID),
    VolunteerID    INTEGER NOT NULL REFERENCES Volunteer (VolunteerID),
    Quantity       INTEGER NOT NULL CHECK (Quantity > 0),
    DistributedOn  TEXT NOT NULL DEFAULT CURRENT_DATE
);
