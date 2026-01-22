 InsureLink  Decentralized Insurance Marketplace


 InsureLink

A decentralized insurance marketplace for crypto assets and smart contract coverage built on the Stacks blockchain using Clarity.

 Overview

InsureLink is a smart contractbased insurance platform that enables:
 Insurance Issuers to create and manage insurance products
 Users to purchase coverage for crypto assets and smart contracts
 Policyholders to file and track claims
 Decentralized Management of claim approval and dispute resolution

 Features

 1. Policy Creation
Insurance issuers can create policies by specifying:
 Policy type (e.g., "smartcontractcoverage", "assetprotection")
 Coverage amount (maximum payout)
 Premium amount (cost to purchase)
 Duration in blocks (policy validity period)

 2. Policy Purchase
Users can browse and purchase insurance policies with:
 Automatic policy activation upon purchase
 Tracking of purchase date and expiration
 Policy status management
 No claim limit enforcement initially

 3. Claims Management
Policyholders can file claims with:
 Policy reference and requested amount
 Automatic claim tracking with unique IDs
 Status transitions (pending → approved/rejected)
 Issuercontrolled approval workflow

 4. Coverage Tracking
Realtime monitoring of:
 Total coverage locked across all policies
 Claims paid per policy
 Active policies and holders
 Claim resolution history

 Smart Contract Architecture

 Data Maps

policies: Stores policy metadata
 policyid: Unique identifier
 issuer: Creator/manager of policy
 policytype: Category of coverage
 coverageamount: Maximum claim payout
 premiumamount: Cost to purchase
 durationblocks: Validity period
 createdat: Policy creation block
 active: Policy status
 claimspaid: Total paid from this policy

policyholders: Tracks policy ownership
 policyid + holder: Composite key
 purchasedate: When policy was bought
 expirationblock: When policy expires
 active: Current holder status
 claimed: Whether claim already filed

claims: Manages claim lifecycle
 claimid: Unique identifier
 policyid: Associated policy
 claimant: User filing claim
 amountrequested: Claim payout amount
 status: "pending", "approved", or "rejected"
 createdat: Claim submission block
 resolvedat: Resolution block

 Public Functions

createpolicy(policytype, coverageamount, premiumamount, durationblocks)
 Creates new insurance product
 Only callable by issuer
 Returns policyid on success
 Validates amounts are positive

purchasepolicy(policyid)
 Purchases coverage for caller
 Checks policy exists and is active
 Sets expiration based on duration
 Updates total locked coverage
 Returns policyid on success

fileclaim(policyid, amountrequested)
 Submits claim for policy
 Validates holder owns policy
 Prevents duplicate claims
 Checks requested amount ≤ coverage
 Returns claimid on success

approveclaim(claimid)
 Approves pending claim
 Only callable by issuer
 Updates policy claimspaid
 Marks holder as claimed
 Returns claimid on success

rejectclaim(claimid)
 Rejects pending claim
 Only callable by issuer
 Updates claim status
 Returns claimid on success

deactivatepolicy(policyid)
 Disables policy
 Only callable by issuer
 Prevents new purchases
 Returns policyid on success

 ReadOnly Functions

getpolicy(policyid): Returns policy details or none
getpolicyholder(policyid, holder): Returns holder details or none
getclaim(claimid): Returns claim details or none
gettotalcoverage(): Returns total locked coverage amount
getpolicycount(): Returns total policies created
getclaimcount(): Returns total claims filed

 Error Codes

 `401 (ERRUNAUTHORIZED)`: Caller lacks required permissions
 `402 (ERRINVALIDAMOUNT)`: Amount validation failed
 `403 (ERRPOLICYNOTFOUND)`: Policy does not exist
 `404 (ERRPOLICYINACTIVE)`: Policy is not active
 `405 (ERRINVALIDCLAIM)`: Claim validation failed
 `406 (ERRCLAIMNOTFOUND)`: Claim does not exist
 `407 (ERRALREADYCLAIMED)`: Holder already claimed once
 `408 (ERRINSUFFICIENTFUNDS)`: Insufficient balance for operation

 Usage Example

1. Create Policy (as issuer)

   createpolicy "smartcontractcoverage" u1000000 u500 u52560


2. Purchase Policy (as user)

   purchasepolicy u0


3. File Claim (as policyholder)

   fileclaim u0 u500000


4. Approve Claim (as issuer)

   approveclaim u0


 Testing

Run tests with Clarinet:
bash
clarinet check
clarinet test


All code passes `clarinet check` without errors or warnings.

 Future Enhancements

 Multisig governance for claim approval
 Stablecoin settlement integration
 Risk scoring and dynamic premiums
 Reinsurance mechanisms
 Claims pool management
 Policy nesting and composability

 License

MIT

 Contributing

Contributions welcome. Please submit PRs with test coverage and documentation updates.