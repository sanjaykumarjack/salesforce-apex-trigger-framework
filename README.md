# Salesforce Apex Trigger Handler Framework

A production-grade Salesforce Apex trigger architecture 
demonstrating enterprise development patterns used in 
real-world implementations.

## What This Demonstrates

- One trigger per object pattern
- Handler class separation (zero business logic in trigger file)
- Static Set-based recursion guard
- Full bulkification (all SOQL outside loops using Map pattern)
- Service class architecture for reusable business logic
- 95%+ Apex test coverage with bulk test data (200 records)
- allOrNone=false for partial DML success handling

## Project Structure
force-app/main/default/
├── triggers/
│ └── AccountTrigger.trigger # Thin router only
├── classes/
│ ├── AccountTriggerHandler.cls # Routes to service methods
│ ├── AccountService.cls # All business logic
│ └── AccountTriggerHandlerTest.cls # 7 test methods, 96% coverage
└── objects/Account/fields/
└── Segment__c.field-meta.xml # Custom segmentation field

## Business Logic Included

| Trigger Event | What It Does |
|---|---|
| Before Insert | Sets default Rating, Type, and Description |
| Before Update | Calculates Account Segment from AnnualRevenue |
| Before Delete | Blocks deletion if open Opportunities exist |
| After Insert | Creates a follow-up Task for every new Account |
| After Update | Syncs Industry change to related Contacts |

## Segment Calculation Logic

| AnnualRevenue | Segment |
|---|---|
| >= 10,000,000 | Enterprise |
| >= 1,000,000 | Mid-Market |
| < 1,000,000 | SMB |
| null | Unclassified |

## How to Deploy to Your Org

```bash
# Clone the repository
git clone https://github.com/yourusername/salesforce-apex-trigger-framework.git
cd salesforce-apex-trigger-framework

# Authenticate to your Salesforce org
sf org login device --alias my-org

# Deploy to your org
sf project deploy start --source-dir force-app --target-org my-org

# Run tests
sf apex run test --target-org my-org --test-level RunLocalTests
```

## Test Results

Tests Ran: 7
Pass Rate: 100%
Code Coverage: 96%


## Technologies

Apex  ·  Salesforce DX  ·  Salesforce CLI  ·  Git  ·  VS Code

## Author

Sanjay Kumar Punyamanthula
[LinkedIn](https://linkedin.com/in/sanjay-kumar-punyamanthula)  ·  
[Trailhead](https://trailhead.salesforce.com/me/yourprofile)