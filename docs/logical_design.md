# Logical Database Design

*Original logical design document, with grader comments preserved at the bottom.*

Primary keys are bold and blue in the source doc (formatting lost in this conversion).

## Filer
- Attributes:
  - filer ID: string
- Foreign keys: None
- Constraints: None

## Party
- Attributes:
  - Party id: string
  - Party description: string
- Foreign keys: None

## Person
- Attributes:
  - Filer ID: string
  - First name: string
  - Last name: string
  - DD_pid: string
- Candidate keys: Filer ID [a]
- Foreign keys: Filer ID → filer.Filer ID
- Constraints: None

## Lobbying firm
- Attributes:
  - Filer ID: string
  - firm_name: string
  - city: string
  - State: char
  - zip_code
- Foreign keys: Filer ID → Organization.Filer ID
- Constraints [b][c]: None

## Organization
- Attributes:
  - Filer ID: string
  - org_name: string
- Candidate keys: Filer ID
- Foreign keys: Filer ID → filer.Filer ID
- Constraints: None

## Office
- Attributes:
  - Office ID: int
  - Office_cd: int
  - Office_desc: string
  - Juris_cd: int
  - Juris_desc: string
  - Dist_no: int
- Foreign keys: None
- Constraints: unique (office_cd, office_desc, juris_cd, juris_desc, dist_no)

## Campaign committee
- Attributes: Filer ID, Name, City, Zip, _type, Disclosure date
- Foreign keys: Filer ID → Filer.Filer ID
- Constraints: None

## Focused committee
- Attributes: Filer ID
- Foreign keys: Filer ID → Campaign committee.Filer ID

## Controlled committee
- Attributes: Filer ID
- Foreign keys: Filer ID → Campaign committee.Filer ID
- Constraints: Controlled committee must be present in the Control table [d][e][f]

## Non-focused committee
- Attributes: Filer ID
- Foreign keys: Filer ID → Campaign committee

## Ballot measure committee
- Attributes: Filer ID
- Foreign keys: Filer ID → Focused committee.Filer ID
- Constraints: None

## Expenditure
- Attributes: Filing ID, Line_item, Amount, Date_expended
- Foreign keys: (covered in subtypes)
- Constraints: Expenditure must be present in the Influence table

## Campaign contribution
- Attributes: Filing ID, Line_item, Amount, _date
- Foreign keys: None
- Constraints: None

## Campaign expenditure
- Attributes: Filing ID, Line_item
- Foreign keys: (Filing ID, line_item) → Expenditure
- Constraints: Campaign expenditure must be present in the Expend table

## Independent expenditure
- Attributes: Filing ID, line_item, Filer ID
- Foreign keys:
  - (Filing ID, line_item) → expenditure
  - Filer ID → Filer
- Constraints: None [g]

## Bill
- Attributes: Bill ID, State, Type, Prefix, Num, Session_year
- Foreign keys: None
- Constraints: None

## Lobbyist
- Attributes: Filer ID
- Foreign keys: Filer ID → Person.Filer ID

## Candidate
- Attributes: filer_id, middle_name, title, suffix, city, state, zip, phone, fax, email
- Foreign keys: Filer ID → Person.Filer ID
- Constraints: None

## Campaign
- Attributes: Campaign_id, Office, Candidate, _date
- Candidate keys: (Level, date, Office, campaign_id)
- Foreign keys:
  - Office → office.Office ID
  - Candidate → candidate.Filer ID
- Constraints: unique (_date, office, candidate)

## Hire
- Attributes: Organization, Lobbying firm
- Foreign keys:
  - Organization → Organization.Filer ID
  - Lobbying firm → Lobbying firm.Filer ID
- Constraints: None

## Employ
- Attributes: Organization, Lobbyist
- Foreign keys:
  - Organization → Organization.Filer ID
  - Lobbyist → Lobbyist.Filer ID
- Constraints: None

## Control
- Attributes: Campaign, Committee
- Foreign keys:
  - Campaign → Campaign.campaign_id
  - Committee → Controlled committee.Filer ID
- Constraints: Committee is unique [h]

## Lobby
- Attributes: Organization, Lobbying firm, Bill
- Foreign keys:
  - (Organization, Lobbying firm) → Hire
  - Organization → Organization.filer_id
  - Lobbying firm → Lobbying firm.filer_id
  - Bill → Bill.Bill ID
- Constraints: None

## Influence
- Attributes: Exp filing, line item, Campaign id [i][j]
- Foreign keys:
  - (filing id, line item) → Expenditure [k]
  - campaign id → campaign.campaign ID
- Constraints: None

## Expend
- Attributes: Exp filing, line item, Committee
- Foreign keys:
  - (Exp filing, line item) → Campaign Expenditure
  - Committee → Focused committee.filer ID
- Constraints: None

## Benefit
- Attributes: Exp filing, line item, Committee
- Foreign keys:
  - (Exp filing, line item) → Campaign contribution
  - Committee → Campaign committee.filer ID
- Constraints: None

## juris_cd_lookup
- Attributes: Code, _desc
- Foreign keys: None
- Constraints: None

## office_cd_lookup
- Attributes: Code, _desc
- Foreign keys: None
- Constraints: None

---

### Grader notes (from feedback comments)
- [a] Primary key, really, not a candidate key.
- [b] Should be defined after Organization.
- [c] Deduction: -1
- [d] Include the Foreign Key to the Campaign that controls the committee?
- [e] Deduction: -1
- [f] Your decision to split ControlledCommittee and Control tables is valid, but it is a poor design choice here.
- [g] You should include Foreign Key to Campaign here as well.
- [h] This could be integrated with the Controlled Committee table.
- [i] Should be integrated within Independent Expenditure.
- [j] Deduction: -1
- [k] Independent Expenditure.
