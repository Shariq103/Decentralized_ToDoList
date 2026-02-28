// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import {Test} from "forge-std/Test.sol";
import {ToDoList} from "../src/ToDoList.sol";

contract ToDoListTest is Test {
    ToDoList public list;
    address public user;

    event TaskAdded(address indexed user, string text);
    event TaskCompleted(address indexed user, uint256 index);
    event TaskDeleted(address indexed user, uint256 index);
    event TaskEdited(address indexed user, uint256 index, string newText);

    function setUp() public {
        list = new ToDoList();
    }

    function testAddTask() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        vm.expectEmit(true, false, false, true);
        emit TaskAdded(user, "Attend meeting");
        list.addTask("Attend meeting");
        task = list.getMyAllTasks();
        vm.stopPrank();
        assertEq(task.length, 1);
        assertEq(task[0].text, "Attend meeting");
        assertEq(task[0].completed, false);
        assertEq(task[0].active, true);
    }

    function testTaskCompleted() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        list.addTask("buy milk");
        vm.expectEmit(true, false, false, true);
        emit TaskCompleted(user, 0);
        list.taskCompleted(0);
        task = list.getMyAllTasks();
        vm.stopPrank();
        assertEq(task.length, 1);
        assertEq(task[0].text, "buy milk");
        assertEq(task[0].completed, true);
        assertEq(task[0].active, true);
    }

    function testTaskCompletedRevertsIfAlreadyCompleted() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("Go for a walk");
        list.taskCompleted(0);
        vm.expectRevert(ToDoList.TaskAlreadyCompleted.selector);
        list.taskCompleted(0);
    }

    function testDeleteTask() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        list.addTask("Build");
        list.taskCompleted(0);
        vm.expectEmit(true, false, false, true);
        emit TaskDeleted(user, 0);
        list.deleteTask(0);
        task = list.getMyAllTasks();
        vm.stopPrank();
        assertEq(task[0].active, false);
    }

    function testDeleteWithoutCompleteReverts() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("Build");
        vm.expectRevert(ToDoList.TaskNotCompleted.selector);
        list.deleteTask(0);
    }

    function testDeleteTaskRevertsIfAlreadyDeleted() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("Meditation Time");
        list.taskCompleted(0);
        list.deleteTask(0);
        vm.expectRevert(ToDoList.TaskNotActive.selector);
        list.deleteTask(0);
    }

    function testDeleteTaskRevertsIfInvalidIndex() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("Do homework");
        list.taskCompleted(0);
        vm.expectRevert(ToDoList.InvalidIndex.selector);
        list.deleteTask(1);
    }

    function testEditTask() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        list.addTask("Meeting");
        vm.expectEmit(true, false, false, true);
        emit TaskEdited(user, 0, "Meeting at 10");
        list.editTask(0, "Meeting at 10");
        task = list.getMyAllTasks();
        vm.stopPrank();
        assertEq(task[0].text, "Meeting at 10");
    }

    function testEditTaskRevertsIfCompleted() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("Do Exercise");
        list.taskCompleted(0);
        vm.expectRevert(ToDoList.TaskAlreadyCompleted.selector);
        list.editTask(0, "Attend meeting at 10 AM");
    }

    function testEditTaskRevertsIfInvalidIndex() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("Do Exercise");
        vm.expectRevert(ToDoList.InvalidIndex.selector);
        list.editTask(1, "Attend meeting at 10 AM");
    }
    function testEditTaskRevertsIfEmptyText() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("Do Exercise");
        vm.expectRevert(ToDoList.MoreTextPlease.selector);
        list.editTask(0, "");
    }

    function testAddTaskRevertsIfEmptyText() public {
        user = address(1);
        vm.startPrank(user);
        vm.expectRevert(ToDoList.MoreTextPlease.selector);
        list.addTask("");
    }

    function testAddTaskRevertsIfTooLongText() public {
        user = address(1);
        vm.startPrank(user);
        vm.expectRevert(ToDoList.LessTextPlease.selector);
        list.addTask(
            "This is a very long text that exceeds the maximum allowed length of 30 characters."
        );
    }

    function testTaskCompletedRevertsIfInvalidIndex() public {
        user = address(1);
        vm.startPrank(user);
        list.addTask("buy milk");
        vm.expectRevert(ToDoList.InvalidIndex.selector);
        list.taskCompleted(1);
    }

    function testTaskCompletedRevertsIfDeleted() public {
        user = address(1);
        vm.startPrank(user);

        list.addTask("buy milk");
        list.taskCompleted(0);
        list.deleteTask(0);

        vm.expectRevert(ToDoList.TaskNotActive.selector);
        list.taskCompleted(0); // deleted task → TaskNotActive
    }

    function testEditTaskRevertsIfDeleted() public {
        user = address(1);
        vm.startPrank(user);

        list.addTask("buy milk");
        list.taskCompleted(0);
        list.deleteTask(0);

        vm.expectRevert(ToDoList.TaskNotActive.selector);
        list.editTask(0, "buy cow milk");
    }

    function testGetMyAllTasks() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        list.addTask("Awake on 5 AM");
        list.taskCompleted(0);
        list.deleteTask(0);

        list.addTask("Go for a walk");
        list.taskCompleted(1);
        list.deleteTask(1);

        list.addTask("Have breakfast");
        list.taskCompleted(2);

        list.addTask("take a shower");
        list.taskCompleted(3);

        list.addTask("Go to office");
        list.addTask("Attend meeting");

        task = list.getMyAllTasks();
        vm.stopPrank();

        assertEq(task.length, 6);

        assertEq(task[0].text, "Awake on 5 AM");
        assertEq(task[1].text, "Go for a walk");
        assertEq(task[2].text, "Have breakfast");
        assertEq(task[3].text, "take a shower");
        assertEq(task[4].text, "Go to office");
        assertEq(task[5].text, "Attend meeting");

        assertEq(task[0].completed, true);
        assertEq(task[1].completed, true);
        assertEq(task[2].completed, true);
        assertEq(task[3].completed, true);
        assertEq(task[4].completed, false);
        assertEq(task[5].completed, false);

        assertEq(task[0].active, false);
        assertEq(task[1].active, false);
        assertEq(task[2].active, true);
        assertEq(task[3].active, true);
        assertEq(task[4].active, true);
        assertEq(task[5].active, true);
    }

    function testGetMyAllActiveTasks() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        list.addTask("Go to office");
        list.addTask("Attend meeting");
        task = list.getMyAllActiveTasks();
        vm.stopPrank();
        assertEq(task.length, 2);
        assertEq(task[0].text, "Go to office");
        assertEq(task[1].text, "Attend meeting");
        assertEq(task[0].completed, false);
        assertEq(task[1].completed, false);
        assertEq(task[0].active, true);
        assertEq(task[1].active, true);
    }

    function testGetMyAllCompletedTasks() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        list.addTask("buy milk");
        list.taskCompleted(0);
        list.addTask("Go for a walk");
        list.taskCompleted(1);
        task = list.getMyAllCompletedTasks();
        vm.stopPrank();
        assertEq(task.length, 2);
        assertEq(task[0].text, "buy milk");
        assertEq(task[1].text, "Go for a walk");
        assertEq(task[0].completed, true);
        assertEq(task[1].completed, true);
        assertEq(task[0].active, true);
        assertEq(task[1].active, true);
    }

    function testGetMyAllDeletedTasks() public {
        ToDoList.Task[] memory task;
        user = address(1);
        vm.startPrank(user);
        list.addTask("Awake on 5 AM");
        list.taskCompleted(0);
        list.deleteTask(0);
        list.addTask("Go for a walk");
        list.taskCompleted(1);
        list.deleteTask(1);
        task = list.getMyAllDeletedTasks();
        vm.stopPrank();
        assertEq(task.length, 2);
        assertEq(task[0].text, "Awake on 5 AM");
        assertEq(task[1].text, "Go for a walk");
        assertEq(task[0].completed, true);
        assertEq(task[1].completed, true);
        assertEq(task[0].active, false);
        assertEq(task[1].active, false);
    }
    function testMultiUserIsolation() public {
        ToDoList.Task[] memory task;

        // User 1
        vm.startPrank(address(1));
        list.addTask("join gym");
        list.addTask("attend meeting");
        vm.stopPrank();

        // User 2
        vm.startPrank(address(2));
        list.addTask("buy groceries");
        vm.stopPrank();

        vm.startPrank(address(1));
        task = list.getMyAllTasks();
        vm.stopPrank();

        assertEq(task.length, 2);
        assertEq(task[0].text, "join gym");
        assertEq(task[1].text, "attend meeting");
    }

    function testGetEmptyTasks() public {
        ToDoList.Task[] memory task;

        user = address(1);
        vm.startPrank(user);

        task = list.getMyAllTasks();

        vm.stopPrank();

        assertEq(task.length, 0);
    }
}
