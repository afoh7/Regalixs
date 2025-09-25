Regalix 👑
Fantasy Kingdom Inheritance Smart Contract
Regalix is a sophisticated Stacks blockchain smart contract that enables nobles to establish kingdoms, designate heirs, and manage royal succession in a decentralized fantasy realm. Create your own digital dynasty with automated inheritance rules, treasure distribution, and regent management.

🏰 Features
Kingdom Management
Establish Kingdoms: Create your own royal domain with designated regents
Royal Succession: Automated inheritance system with customizable rules
Throne Abdication: Voluntary transfer of power
Regent Management: Appoint trusted advisors to manage succession
Heir Designation
Multiple Heirs: Designate multiple heirs with custom inheritance portions
Treasure Types: Distribute various types of royal treasures
Royal Decrees: Attach personal messages to inheritance designations
Portion Validation: Automatic validation of inheritance distributions
Noble Presence System
Activity Tracking: Monitor royal presence and activity
Reign Duration: Set custom reign periods (30-365 days)
Automatic Succession: Trigger succession when nobles are absent
🎯 Contract Architecture
Data Structures
Royal Kingdoms
{
    ruling: bool,                    ;; Whether the kingdom is actively ruled
    regent: principal,               ;; Appointed regent for succession management
    last-decree: uint,              ;; Block height of last royal activity
    succession-completed: bool,      ;; Whether succession has been executed
    total-portions: uint            ;; Total inheritance portions distributed
}
Royal Heirs
{
    inheritance-portion: uint,       ;; Percentage of inheritance (1-100)
    treasure-type: string,          ;; Type of treasure inherited
    royal-decree: optional string   ;; Personal message from ruler
}
Noble Presence
{
    last-royal-appearance: uint,    ;; Block height of last activity
    reign-duration: uint            ;; Duration of reign period in blocks
}
🔧 Installation & Deployment
Prerequisites
Clarinet installed
Stacks wallet configured
Basic understanding of Clarity smart contracts
Deploy to Testnet
# Clone the repository
git clone <repository-url>
cd regalix

# Test the contract
clarinet test

# Deploy to testnet
clarinet deploy --testnet
Deploy to Mainnet
clarinet deploy --mainnet
📚 Usage Guide
1. Establish a Kingdom
Create your royal domain by establishing a kingdom with a designated regent:

(contract-call? .regalix establish-kingdom 'SP2EXAMPLE...REGENT)
Parameters:

regent: Principal address of the trusted regent who can execute succession
2. Designate Heirs
Assign inheritance portions to your chosen heirs:

(contract-call? .regalix designate-heir 
    'SP2EXAMPLE...HEIR 
    u50 
    "GOLD" 
    (some u"May this gold bring prosperity to our realm"))
Parameters:

heir: Principal address of the heir
portion: Inheritance percentage (1-100)
treasure: Type of treasure (see valid types below)
decree: Optional royal message
3. Royal Appearance
Maintain your presence to prevent automatic succession:

(contract-call? .regalix royal-appearance (some u5184000)) ;; ~60 days
Parameters:

optional-duration: Optional reign duration in blocks (30-365 days)
4. Execute Succession
Regents can execute succession when conditions are met:

(contract-call? .regalix execute-succession 'SP2EXAMPLE...RULER)
5. Abdicate Throne
Voluntarily transfer power:

(contract-call? .regalix abdicate-throne)
💎 Valid Treasure Types
Regalix supports the following treasure types for inheritance:

GOLD - Traditional currency and golden artifacts
SILVER - Silver coins and precious metals
JEWELS - Precious gems and jewelry
MAGICAL-ARTIFACT - Enchanted items and magical tools
ROYAL-LANDS - Territory and real estate holdings
ANCIENT-RELIC - Historical artifacts and heirlooms
🔍 Read-Only Functions
Query Kingdom Status
(contract-call? .regalix get-kingdom 'SP2EXAMPLE...RULER)
Check Heir Information
(contract-call? .regalix get-heir 'SP2EXAMPLE...RULER 'SP2EXAMPLE...HEIR)
Verify Active Ruling
(contract-call? .regalix is-kingdom-ruling 'SP2EXAMPLE...RULER)
Check Noble Presence
(contract-call? .regalix get-noble-presence 'SP2EXAMPLE...RULER)
Get Valid Treasure Types
(contract-call? .regalix get-valid-treasure-types)
⚠️ Error Codes
Code	Error	Description
u100	ERR-NOT-NOBLE	Caller is not authorized
u101	ERR-KINGDOM-EXISTS	Kingdom already established
u102	ERR-KINGDOM-NOT-FOUND	Kingdom does not exist
u103	ERR-INVALID-HEIR	Invalid heir designation
u104	ERR-SUCCESSION-COMPLETE	Succession already executed
u105	ERR-INSUFFICIENT-TREASURY	Insufficient funds
u106	ERR-INVALID-REIGN-PERIOD	Invalid reign duration
u107	ERR-NO-INHERITANCE	No inheritance designated
u108	ERR-INVALID-REGENT	Invalid regent selection
u109	ERR-INVALID-TREASURE-TYPE	Unsupported treasure type
u110	ERR-INVALID-ROYAL-DECREE	Invalid decree format
u111	ERR-INVALID-PORTION-SIZE	Invalid inheritance portion
🛡️ Security Features
Input Validation
Portion Limits: Inheritance portions are capped at 100%
Duration Validation: Reign periods limited to 30-365 days
Treasure Validation: Only approved treasure types accepted
Decree Sanitization: Royal decrees are validated and sanitized
Access Control
Noble Authorization: Only kingdom rulers can designate heirs
Regent Permissions: Only appointed regents can execute succession
Self-Reference Prevention: Rulers cannot designate themselves as heirs or regents
State Protection
Succession Finality: Completed successions cannot be reversed
Concurrent Protection: Multiple succession attempts are prevented
Data Integrity: All state changes are validated before execution
🧪 Testing
Run the comprehensive test suite:

clarinet test
Test Coverage
✅ Kingdom establishment and validation
✅ Heir designation with various scenarios
✅ Royal appearance and timing mechanics
✅ Succession execution and authorization
✅ Error handling and edge cases
✅ Read-only function accuracy
🤝 Contributing
We welcome contributions to Regalix! Please follow these guidelines:

Fork the repository
Create a feature branch (git checkout -b feature/amazing-feature)
Write tests for your changes
Ensure all tests pass (clarinet test)
Commit your changes (git commit -m 'Add amazing feature')
Push to the branch (git push origin feature/amazing-feature)
Open a Pull Request