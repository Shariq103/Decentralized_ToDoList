// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/**
 * @title ToDoList
 * @author Mohd Shariq
 * @notice A simple on-chain, user isolated ToDolist smart contract.
 * @dev Supports task creation, completion, editing, soft deletion,
 *      and filtered read functions (active / completed / deleted).
 */

contract ToDoList {
    /** errors */
    error InvalidIndex();
    error TaskNotActive();
    error TaskAlreadyCompleted();
    error TaskNotCompleted();
    error MoreTextPlease();
    error LessTextPlease();

    /** variables */
    uint256 public constant MAX_TEXT_LENGTH = 30;

    /** events */
    event TaskAdded(address indexed user, string text);
    event TaskCompleted(address indexed user, uint256 index);
    event TaskDeleted(address indexed user, uint256 index);
    event TaskEdited(address indexed user, uint256 index, string newText);

    mapping(address => Task[]) private myTask;

    struct Task {
        string text; //task description
        bool completed; //done or not
        bool active; //exists or deleted
    }

    /**   BIGGNER CODE STYLE: this contains more gas.//
        function addTask(string memory text) public returns (Task memory) {
         myTask[msg.sender].push(Task(text, false, true));
         return Task(text, false, true);
        } */

    // PROFESSIONAL CODE STYLE: this takes less gas.//
    function addTask(string memory text) public {
        if (bytes(text).length == 0) revert MoreTextPlease();
        if (bytes(text).length >= MAX_TEXT_LENGTH) revert LessTextPlease();

        myTask[msg.sender].push(Task(text, false, true));
        emit TaskAdded(msg.sender, text);
    }

    function deleteTask(uint256 index) public {
        if (index >= myTask[msg.sender].length) revert InvalidIndex();
        if (!myTask[msg.sender][index].active) revert TaskNotActive();
        if (!myTask[msg.sender][index].completed) revert TaskNotCompleted();

        myTask[msg.sender][index].active = false;

        emit TaskDeleted(msg.sender, index);
    }

    function taskCompleted(uint256 index) public {
        if (index >= myTask[msg.sender].length) revert InvalidIndex();
        if (!myTask[msg.sender][index].active) revert TaskNotActive();
        if (myTask[msg.sender][index].completed) revert TaskAlreadyCompleted();

        myTask[msg.sender][index].completed = true;
        emit TaskCompleted(msg.sender, index);
    }

    function editTask(uint256 index, string memory _newText) public {
        if (index >= myTask[msg.sender].length) revert InvalidIndex();
        if (!myTask[msg.sender][index].active) revert TaskNotActive();
        if (myTask[msg.sender][index].completed) revert TaskAlreadyCompleted();
        if (bytes(_newText).length == 0) revert MoreTextPlease();
        if (bytes(_newText).length >= MAX_TEXT_LENGTH) revert LessTextPlease();

        myTask[msg.sender][index].text = _newText;
        emit TaskEdited(msg.sender, index, _newText);
    }

    function getMyAllTasks() public view returns (Task[] memory) {
        return myTask[msg.sender];
    }

    function getMyAllActiveTasks() public view returns (Task[] memory) {
        uint256 countI = 0;
        uint256 length = myTask[msg.sender].length;
        for (uint256 i = 0; i < length; i++) {
            if (myTask[msg.sender][i].active) countI++;
        }

        Task[] memory activeTasks = new Task[](countI);

        uint256 countJ = 0;
        for (uint256 i = 0; i < length; i++) {
            if (myTask[msg.sender][i].active) {
                activeTasks[countJ] = myTask[msg.sender][i];
                countJ++;
            }
        }
        return activeTasks;
    }

    function getMyAllCompletedTasks() public view returns (Task[] memory) {
        uint256 countI = 0;
        uint256 length = myTask[msg.sender].length;
        for (uint256 i = 0; i < length; i++) {
            if (myTask[msg.sender][i].completed) countI++;
        }

        Task[] memory completedTasks = new Task[](countI);

        uint256 countJ = 0;
        for (uint256 i = 0; i < length; i++) {
            if (myTask[msg.sender][i].completed) {
                completedTasks[countJ] = myTask[msg.sender][i];
                countJ++;
            }
        }
        return completedTasks;
    }

    // Delete == InactiveTasks
    function getMyAllDeletedTasks() public view returns (Task[] memory) {
        uint256 countI = 0;
        uint256 length = myTask[msg.sender].length;
        for (uint256 i = 0; i < length; i++) {
            if (!myTask[msg.sender][i].active) countI++;
        }

        Task[] memory deletedTasks = new Task[](countI);

        uint256 countJ = 0;
        for (uint256 i = 0; i < length; i++) {
            if (!myTask[msg.sender][i].active) {
                deletedTasks[countJ] = myTask[msg.sender][i];
                countJ++;
            }
        }
        return deletedTasks;
    }
}
