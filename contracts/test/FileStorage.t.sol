// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// Importing Foundry's Test utilities and console for debugging
import {Test, console} from "forge-std/Test.sol";

// Importing the contract to be tested
import {FileStorage} from "../src/FileStorage.sol";

/**
 * @title FileStorageTest
 * @dev Test contract for verifying the functionality of FileStorage.sol
 * Uses Foundry's testing framework to simulate different users and scenarios.
 */
contract FileStorageTest is Test {
    // Instance of the contract being tested
    FileStorage public fileStorage;

    // Test user addresses (created using Foundry's helper `makeAddr`)
    address public user1 = makeAddr("user1");
    address public user2 = makeAddr("user2");

    /**
     * @dev Setup function runs before every test.
     * It deploys a new instance of FileStorage for isolation.
     */
    function setUp() public {
        fileStorage = new FileStorage();
    }

    // --------------------------------------------------------
    // ✅ Test: Upload single file and validate stored metadata
    // --------------------------------------------------------
    function testUploadFile() public {
        // Simulate user1 calling the function
        vm.prank(user1);
        fileStorage.uploadFile("QmTestHash123", "test.txt", 1024);

        // Fetch total files and next file ID
        (uint256 totalFiles, uint256 nextFileId) = fileStorage.getStats();

        // Assert that 1 file was uploaded and next ID incremented
        assertEq(totalFiles, 1);
        assertEq(nextFileId, 1);

        // Retrieve the uploaded file's data
        FileStorage.FileInfo memory file = fileStorage.getFile(0);

        // Validate metadata matches expected values
        assertEq(file.ipfsHash, "QmTestHash123");
        assertEq(file.fileName, "test.txt");
        assertEq(file.fileSize, 1024);
        assertEq(file.uploader, user1);
        assertTrue(file.exists);
    }

    // --------------------------------------------------------
    // ✅ Test: Delete file and verify removal
    // --------------------------------------------------------
    function testDeleteFile() public {
        // user1 uploads a file
        vm.prank(user1);
        fileStorage.uploadFile("QmTestHash", "test.txt", 1024);

        // Confirm file count before deletion
        (uint256 totalFilesBefore,) = fileStorage.getStats();
        assertEq(totalFilesBefore, 1);

        // user1 deletes the file
        vm.prank(user1);
        fileStorage.deleteFile(0);

        // Confirm total file count decreases
        (uint256 totalFilesAfter,) = fileStorage.getStats();
        assertEq(totalFilesAfter, 0);

        // Check that the file no longer exists
        assertFalse(fileStorage.fileExists(0));
    }

    // --------------------------------------------------------
    // 🚫 Test: Prevent deleting a file uploaded by another user
    // --------------------------------------------------------
    function testCannotDeleteOthersFile() public {
        // user1 uploads a file
        vm.prank(user1);
        fileStorage.uploadFile("QmTestHash", "test.txt", 1024);

        // user2 tries to delete user1's file — should revert
        vm.prank(user2);
        vm.expectRevert("Not the file owner");
        fileStorage.deleteFile(0);
    }

    // --------------------------------------------------------
    // 🚫 Test: Prevent duplicate IPFS hash uploads
    // --------------------------------------------------------
    function testCannotUploadDuplicateHash() public {
        // user1 uploads a file with certain IPFS hash
        vm.prank(user1);
        fileStorage.uploadFile("QmTestHash", "test.txt", 1024);

        // user2 tries to upload another file with same hash — should revert
        vm.prank(user2);
        vm.expectRevert("File with this IPFS hash already exists");
        fileStorage.uploadFile("QmTestHash", "another.txt", 2048);
    }

    // --------------------------------------------------------
    // 🚫 Test: Prevent uploading invalid or empty file data
    // --------------------------------------------------------
    function testCannotUploadEmptyData() public {
        // Case 1: Empty IPFS hash
        vm.prank(user1);
        vm.expectRevert("IPFS hash cannot be empty");
        fileStorage.uploadFile("", "test.txt", 1024);

        // Case 2: Empty file name
        vm.expectRevert("File name cannot be empty");
        fileStorage.uploadFile("QmHash", "", 1024);

        // Case 3: File size = 0
        vm.expectRevert("File size must be greater than 0");
        fileStorage.uploadFile("QmHash", "test.txt", 0);
    }

    // --------------------------------------------------------
    // ✅ Test: Retrieve multiple files at once using getFiles()
    // --------------------------------------------------------
    function testGetFiles() public {
        // user1 uploads two files
        vm.startPrank(user1);
        fileStorage.uploadFile("QmHash1", "file1.txt", 512);
        fileStorage.uploadFile("QmHash2", "file2.txt", 1024);
        vm.stopPrank();

        // Prepare array of file IDs to fetch
        uint256 ;
        fileIds[0] = 0;
        fileIds[1] = 1;

        // Call getFiles() to retrieve multiple files in a single call
        FileStorage.FileInfo[] memory files = fileStorage.getFiles(fileIds);

        // Validate that both files are returned with correct data
        assertEq(files.length, 2);
        assertEq(files[0].fileName, "file1.txt");
        assertEq(files[1].fileName, "file2.txt");
    }
}
