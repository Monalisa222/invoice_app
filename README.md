## Improvements Done

- Converted money handling to cents to avoid floating point issues
- Added MoneyConvertible concern for reusable logic
- Implemented validation for data integrity
- Added `with_lock` to prevent race conditions
- Prevented overpayment
- Added comprehensive RSpec tests
