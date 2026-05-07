# Financial Summary Logic Documentation

## Overview
The financial summary system tracks all financial transactions with precise calculations following strict rules to ensure accurate savings tracking.

## Transaction Types

### 1. **Income**
- Money received by the user
- Increases net balance
- Example: Salary, bonus, refund

### 2. **Expense**
- Money spent by the user
- Decreases net balance
- Example: Food, transport, shopping

### 3. **Savings Deposit**
- Money moved to savings account
- Recorded as a transaction (not derived from balance)
- Increases savings balance
- Decreases available balance

### 4. **Savings Withdrawal**
- Money withdrawn from savings
- Recorded as a transaction
- Decreases savings balance
- Increases available balance

## Calculation Rules

### Formula Definitions

```
Income = SUM(all transactions where type = "income")
Expense = SUM(all transactions where type = "expense")
Savings Deposits = SUM(all transactions where type = "savings_deposit")
Savings Withdrawals = SUM(all transactions where type = "savings_withdrawal")
```

### Derived Calculations

```
1. Savings Balance = Savings Deposits - Savings Withdrawals
   - Minimum value: 0 (never goes negative)
   - Represents actual money in savings account

2. Net Balance = Income - Expense
   - Can be positive or negative
   - Represents overall financial position

3. Available Balance = Net Balance - Savings Deposits
   - Money available for spending (not in savings)
   - Can be negative if expenses exceed income

4. Total Savings (Lifetime) = Savings Deposits
   - Total amount ever deposited to savings
   - Never decreases (historical record)
```

## Key Principles

### ✅ DO
- Record every savings action as a transaction
- Validate savings balance never goes below zero
- Update all calculations when transactions change
- Support editing and deleting transactions
- Recalculate all dependent values on any change

### ❌ DON'T
- Derive savings from remaining balance
- Allow savings balance to go negative
- Skip recording savings transactions
- Forget to update calculations on edits/deletes

## Example Scenario

### Initial State
```
Income: ₹0
Expense: ₹0
Savings Deposits: ₹0
Savings Withdrawals: ₹0
```

### After Income Transaction (₹10,000)
```
Income: ₹10,000
Expense: ₹0
Savings Deposits: ₹0
Savings Withdrawals: ₹0
---
Net Balance: ₹10,000
Available Balance: ₹10,000
Savings Balance: ₹0
```

### After Expense Transaction (₹2,000)
```
Income: ₹10,000
Expense: ₹2,000
Savings Deposits: ₹0
Savings Withdrawals: ₹0
---
Net Balance: ₹8,000
Available Balance: ₹8,000
Savings Balance: ₹0
```

### After Savings Deposit (₹3,000)
```
Income: ₹10,000
Expense: ₹2,000
Savings Deposits: ₹3,000
Savings Withdrawals: ₹0
---
Net Balance: ₹8,000
Available Balance: ₹5,000 (8,000 - 3,000)
Savings Balance: ₹3,000
Total Savings (Lifetime): ₹3,000
```

### After Savings Withdrawal (₹1,000)
```
Income: ₹10,000
Expense: ₹2,000
Savings Deposits: ₹3,000
Savings Withdrawals: ₹1,000
---
Net Balance: ₹8,000
Available Balance: ₹6,000 (8,000 - 3,000 + 1,000)
Savings Balance: ₹2,000 (3,000 - 1,000)
Total Savings (Lifetime): ₹3,000 (unchanged)
```

## Implementation Details

### Database Storage
Each transaction stores:
- `id`: Unique identifier
- `title`: Transaction description
- `amount`: Transaction amount
- `date`: Transaction date
- `category`: Transaction category
- `type`: Transaction type (income, expense, savings_deposit, savings_withdrawal)
- `isIncome`: Boolean flag (for backward compatibility)
- `uid`: User ID
- `createdAt`: Creation timestamp
- `updatedAt`: Last update timestamp

### Calculation Methods

#### Global Summary
```dart
FinancialSummary getFinancialSummary()
```
Calculates summary for all transactions.

#### Monthly Summary
```dart
FinancialSummary getFinancialSummaryForMonth(DateTime month)
```
Calculates summary for transactions in a specific month.

### Validation Rules

1. **Savings Balance Validation**
   - Always clamped to minimum 0
   - Formula: `max(0, Deposits - Withdrawals)`

2. **Transaction Integrity**
   - Every savings action must be recorded
   - No implicit calculations from balance

3. **Edit/Delete Operations**
   - Automatically recalculate all summaries
   - Update UI through Provider notifications

## UI Components

### FinancialSummaryWidget
Displays all financial metrics:
- Income
- Expense
- Net Balance
- Savings Deposits
- Savings Withdrawals
- Savings Balance
- Available Balance
- Total Savings (Lifetime)

### Color Coding
- **Green**: Positive income
- **Red**: Expenses or negative balance
- **Blue**: Savings deposits
- **Orange**: Savings withdrawals
- **Teal**: Savings balance and available balance

## Testing Checklist

- [ ] Income calculation is correct
- [ ] Expense calculation is correct
- [ ] Savings deposits are recorded
- [ ] Savings withdrawals are recorded
- [ ] Savings balance never goes negative
- [ ] Net balance is accurate
- [ ] Available balance is accurate
- [ ] Total savings lifetime is accurate
- [ ] Editing transactions updates all calculations
- [ ] Deleting transactions updates all calculations
- [ ] Monthly summaries are correct
- [ ] Global summaries are correct
