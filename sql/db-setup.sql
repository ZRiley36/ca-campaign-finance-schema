-- Team name: Schema Schemers
-- Team members: Colin McDonald, Zach Riley, Joseph Dewar.
SHOW TABLES;

CREATE TABLE entity
(
    entity_id CHAR(8) PRIMARY KEY
);

CREATE TABLE payee
(
    filer_id VARCHAR(50) PRIMARY KEY
);

CREATE TABLE person
(
    entity_id   CHAR(8) PRIMARY KEY,
    filer_id    VARCHAR(50) NOT NULL UNIQUE,
    first_name  VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    last_name   VARCHAR(50) NOT NULL,
    FOREIGN KEY (entity_id) REFERENCES entity (entity_id),
    FOREIGN KEY (filer_id) REFERENCES payee (filer_id)
);

CREATE TABLE organization
(
    entity_id CHAR(8) PRIMARY KEY,
    filer_id  VARCHAR(50) NOT NULL UNIQUE,
    org_name  VARCHAR(50) NOT NULL,
    FOREIGN KEY (entity_id) REFERENCES entity (entity_id),
    FOREIGN KEY (filer_id) REFERENCES payee (filer_id)
);

CREATE TABLE lobbying_firm
(
    filer_id  VARCHAR(50) PRIMARY KEY,
    firm_name VARCHAR(50)  NOT NULL,
    address   VARCHAR(100) NOT NULL,
    FOREIGN KEY (filer_id) REFERENCES organization (filer_id)
);

CREATE TABLE office
(
    office_id CHAR(8) PRIMARY KEY
);

CREATE TABLE state_senator
(
    office   CHAR(8) PRIMARY KEY,
    district INT
);

CREATE TABLE assembly_member
(
    office   CHAR(8) PRIMARY KEY,
    district INT
);

CREATE TABLE statewide_office
(
    office CHAR(8) PRIMARY KEY,
    name   VARCHAR(50)
);

create table ballot_election
(
    ballot varchar(50),
    _year int,
    primary key (ballot, _year)
);

CREATE TABLE campaign_committee
(
    entity_id    CHAR(8) PRIMARY KEY,
    filer_id     VARCHAR(50)  NOT NULL,
    amendment_id VARCHAR(50)  NOT NULL,
    com_name     VARCHAR(50)  NOT NULL,
    addr         VARCHAR(100) NOT NULL,
    disclosure   DATE         NOT NULL,
    UNIQUE (filer_id, amendment_id),
    FOREIGN KEY (entity_id) REFERENCES entity (entity_id)
);

CREATE TABLE controlled_committee
(
    entity_id CHAR(8) PRIMARY KEY,
    FOREIGN KEY (entity_id) REFERENCES campaign_committee (entity_id)
);

CREATE TABLE non_targeted_committee
(
    entity_id CHAR(8) PRIMARY KEY,
    FOREIGN KEY (entity_id) REFERENCES campaign_committee (entity_id)
);

CREATE TABLE primarily_formed_committee
(
    entity_id CHAR(8) PRIMARY KEY,
    FOREIGN KEY (entity_id) REFERENCES non_targeted_committee (entity_id)
);

CREATE TABLE ballot_measure_committee
(
    entity_id CHAR(8) PRIMARY KEY,
    FOREIGN KEY (entity_id) REFERENCES non_targeted_committee (entity_id)
);

CREATE TABLE general_purpose_committee
(
    entity_id CHAR(8) PRIMARY KEY,
    FOREIGN KEY (entity_id) REFERENCES non_targeted_committee (entity_id)
);

CREATE TABLE expenditure
(
    filing_id     VARCHAR(50),
    amendment_id  VARCHAR(50),
    amount        DECIMAL(15, 2) NOT NULL,
    date_expended DATE           NOT NULL,
    PRIMARY KEY (filing_id, amendment_id)
);

CREATE TABLE third_party_support
(
    filing_id    VARCHAR(50),
    amendment_id VARCHAR(50),
    PRIMARY KEY (filing_id, amendment_id),
    FOREIGN KEY (filing_id, amendment_id) REFERENCES expenditure (filing_id, amendment_id)
);

CREATE TABLE campaign_contribution
(
    filing_id    VARCHAR(50),
    amendment_id VARCHAR(50),
    PRIMARY KEY (filing_id, amendment_id),
    FOREIGN KEY (filing_id, amendment_id) REFERENCES third_party_support (filing_id, amendment_id)
);

CREATE TABLE campaign_expenditure
(
    filing_id    VARCHAR(50),
    amendment_id VARCHAR(50),
    PRIMARY KEY (filing_id, amendment_id),
    FOREIGN KEY (filing_id, amendment_id) REFERENCES expenditure (filing_id, amendment_id)
);

CREATE TABLE payment
(
    filing_id    VARCHAR(50),
    amendment_id VARCHAR(50),
    PRIMARY KEY (filing_id, amendment_id),
    FOREIGN KEY (filing_id, amendment_id) REFERENCES expenditure (filing_id, amendment_id)
);

CREATE TABLE independent_expenditure
(
    filing_id    VARCHAR(50),
    amendment_id VARCHAR(50),
    PRIMARY KEY (filing_id, amendment_id),
    FOREIGN KEY (filing_id, amendment_id) REFERENCES third_party_support (filing_id, amendment_id),
    FOREIGN KEY (filing_id, amendment_id) REFERENCES payment (filing_id, amendment_id)
);

CREATE TABLE bill
(
    bill_id    CHAR(8) PRIMARY KEY,
    _state     CHAR(2)     NOT NULL,
    start_date DATE        NOT NULL,
    end_date   DATE,
    kind       VARCHAR(50) NOT NULL,
    prefix     VARCHAR(10) NOT NULL,
    num        INTEGER     NOT NULL,
    UNIQUE (_state, start_date, end_date, kind, prefix, num)
);

CREATE TABLE cause
(
    cause_id VARCHAR(50) PRIMARY KEY
);

CREATE TABLE lobbyist
(
    filer_id VARCHAR(50) PRIMARY KEY,
    FOREIGN KEY (filer_id) REFERENCES person (filer_id)
);

CREATE TABLE lawmaker
(
    filer_id VARCHAR(50) PRIMARY KEY,
    term     INTEGER     NOT NULL,
    chamber  VARCHAR(50) NOT NULL,
    district VARCHAR(50) NOT NULL,
    party    VARCHAR(50) NOT NULL,
    FOREIGN KEY (filer_id) REFERENCES person (filer_id)
);

CREATE TABLE candidate
(
    filer_id VARCHAR(50) PRIMARY KEY,
    party    VARCHAR(50) NOT NULL,
    FOREIGN KEY (filer_id) REFERENCES person (filer_id)
);

CREATE TABLE ballot_measure
(
    cause_id     VARCHAR(50) PRIMARY KEY,
    measure_name VARCHAR(100) NOT NULL,
    description  VARCHAR(2000),
    create_date  DATE         NOT NULL,
    FOREIGN KEY (cause_id) REFERENCES cause (cause_id)
);

CREATE TABLE position_election
(
    calendar_year INTEGER NOT NULL,
    office        CHAR(8) NOT NULL,
    PRIMARY KEY (calendar_year, office),
    FOREIGN KEY (office) REFERENCES office (office_id)
);

CREATE TABLE campaign
(
    cause_id      VARCHAR(50) PRIMARY KEY,
    calendar_year INTEGER     NOT NULL,
    office        CHAR(8)     NOT NULL,
    candidate     VARCHAR(50) NOT NULL,
    start_date    DATE        NOT NULL,
    end_date      DATE        NOT NULL,
    UNIQUE (calendar_year, office, candidate),

    FOREIGN KEY (calendar_year, office) REFERENCES position_election (calendar_year, office),
    FOREIGN KEY (candidate) REFERENCES candidate (filer_id)
);

CREATE TABLE hire
(
    organization  CHAR(8),
    lobbying_firm VARCHAR(50),
    PRIMARY KEY (organization, lobbying_firm),
    FOREIGN KEY (organization) REFERENCES organization (entity_id),
    FOREIGN KEY (lobbying_firm) REFERENCES lobbying_firm (filer_id)
);

CREATE TABLE employ
(
    organization CHAR(8),
    lobbyist     VARCHAR(50),
    PRIMARY KEY (organization, lobbyist),
    FOREIGN KEY (organization) REFERENCES organization (entity_id),
    FOREIGN KEY (lobbyist) REFERENCES lobbyist (filer_id)
);

CREATE TABLE control
(
    candidate VARCHAR(50),
    committee CHAR(8),
    PRIMARY KEY (candidate, committee),
    FOREIGN KEY (candidate) REFERENCES candidate (filer_id),
    FOREIGN KEY (committee) REFERENCES controlled_committee (entity_id)
);

CREATE TABLE lobby
(
    organization  CHAR(8),
    lobbying_firm VARCHAR(50),
    bill          CHAR(8),
    PRIMARY KEY (organization, lobbying_firm, bill),
    FOREIGN KEY (organization) REFERENCES organization (entity_id),
    FOREIGN KEY (lobbying_firm) REFERENCES lobbying_firm (filer_id),
    FOREIGN KEY (bill) REFERENCES bill (bill_id)
);

CREATE TABLE influence
(
    exp_filing VARCHAR(50),
    exp_amend  VARCHAR(50),
    cause      VARCHAR(50) NOT NULL,
    PRIMARY KEY (exp_filing, exp_amend),
    FOREIGN KEY (exp_filing, exp_amend) REFERENCES expenditure (filing_id, amendment_id),
    FOREIGN KEY (cause) REFERENCES cause (cause_id)
);

CREATE TABLE expend
(
    exp_filing VARCHAR(50),
    exp_amend  VARCHAR(50),
    committee  CHAR(8) NOT NULL,
    PRIMARY KEY (exp_filing, exp_amend),
    FOREIGN KEY (exp_filing, exp_amend) REFERENCES expenditure (filing_id, amendment_id),
    FOREIGN KEY (committee) REFERENCES controlled_committee (entity_id)
);

CREATE TABLE benefit
(
    exp_filing VARCHAR(50),
    exp_amend  VARCHAR(50),
    committee  CHAR(8) NOT NULL,
    PRIMARY KEY (exp_filing, exp_amend),
    FOREIGN KEY (exp_filing, exp_amend) REFERENCES expenditure (filing_id, amendment_id),
    FOREIGN KEY (committee) REFERENCES campaign_committee (entity_id)
);

CREATE TABLE make
(
    tps_filing VARCHAR(50),
    tps_amend  VARCHAR(50),
    entity     CHAR(8),
    PRIMARY KEY (tps_filing, tps_amend),
    FOREIGN KEY (tps_filing, tps_amend) REFERENCES third_party_support (filing_id, amendment_id),
    FOREIGN KEY (entity) REFERENCES entity (entity_id)
);

CREATE TABLE pay
(
    payment_filing VARCHAR(50),
    payment_amend  VARCHAR(50),
    payee          VARCHAR(50) NOT NULL,
    PRIMARY KEY (payment_filing, payment_amend),
    FOREIGN KEY (payment_filing, payment_amend) REFERENCES payment (filing_id, amendment_id),
    FOREIGN KEY (payee) REFERENCES payee (filer_id)
);