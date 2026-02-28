# Decentralized Task Management Smart Contract

## Overview

This project is a user isolated task management smart contract written in Solidity and tested using Foundry. It focuses on building a clean and predictable system for managing tasks with proper validation, state handling, and test coverage.

Each user interacts with their own independent task list. The contract ensures that every operation follows strict rules, preventing invalid state transitions and maintaining consistency across all actions.

The contract has also been deployed and verified on the Sepolia test network, making it fully testable in a live blockchain environment.

---

## Features

The contract supports the following functionality:

- Add a new task with input validation
- Mark a task as completed
- Edit an existing task with constraints
- Soft delete a task (keeps data, only changes state)
- Retrieve tasks based on different states:
  - All tasks
  - Active tasks
  - Completed tasks
  - Deleted tasks

- Complete user isolation where each address manages its own tasks independently

---

## Sepolia Deployment

The contract has been deployed and verified on Sepolia testnet.

Contract Address:  
0xa7328901C9240A622160e28e6Fe01c79bCCB28EB

You can interact with it directly on Etherscan or through any Web3 interface.

This deployment confirms that the contract works not only in local testing but also in a real network environment.

---

## Contract Design

### Task Structure

Each task is stored using a simple struct:

- text: task description
- completed: whether the task is completed
- active: whether the task is still active or deleted

---

### Storage

Tasks are stored per user using:

mapping(address => Task[]) private myTask;

Each address gets its own isolated list, ensuring no overlap between users.

---

## Validations and Safety

Custom errors are used for clarity and gas efficiency:

- InvalidIndex — accessing a task that does not exist
- TaskNotActive — operating on a deleted task
- TaskAlreadyCompleted — completing an already completed task
- TaskNotCompleted — deleting a task that is not completed
- MoreTextPlease — empty input
- LessTextPlease — input exceeds allowed length

Validation order is carefully structured to match expected behavior and avoid incorrect reverts.

---

## Events

All important state changes emit events:

- TaskAdded
- TaskCompleted
- TaskDeleted
- TaskEdited

These events make it easier to track activity off-chain and integrate with frontends later.

---

## Function Behavior

### addTask

Creates a new task after validating input length.  
The task starts as active and not completed.

### taskCompleted

Marks a task as completed after checking:

- valid index
- task is active
- task is not already completed

### deleteTask

Soft deletes a task after ensuring:

- valid index
- task is active
- task is already completed

### editTask

Updates task text with checks for:

- valid index
- task is active
- task is not completed
- new text is valid

### View Functions

- getMyAllTasks returns all tasks
- getMyAllActiveTasks returns only active tasks
- getMyAllCompletedTasks returns completed tasks
- getMyAllDeletedTasks returns deleted tasks

---

## Testing

Testing is done using Foundry.

Coverage includes:

- All success paths
- Revert conditions for invalid operations
- Edge cases:
  - empty input
  - invalid index
  - deleted tasks
  - repeated actions

- Multi-user isolation

To run tests:

forge test

For detailed output:

forge test -vvvv

---

## Engineering Notes

- Custom errors are used instead of revert strings for gas efficiency
- Soft deletion is used to preserve indexing and avoid shifting arrays
- Validation order is intentional and aligned with expected behavior
- Getter functions are optimized by caching array length in loops

---

## Future Improvements

- Pagination for large datasets
- Task timestamps
- Priority tagging
- Frontend integration
- Further gas optimizations

---

## Author

Mohd Shariq

This project reflects a hands on approach to learning smart contract development with a focus on correctness, testing, and real network deployment.
