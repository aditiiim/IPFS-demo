// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/**
 * @title FileStorage
 * @dev A smart contract for storing IPFS file hashes on Rootstock
 * @notice This contract allows users to upload file metadata to IPFS and store the hash on-chain
 */
contract FileStorage {
    // -----------------------------
    // 🔹 Events
    // -----------------------------

    // Emitted whenever a new file is uploaded to IPFS and stored on-chain
    event FileUploaded(
        address indexed uploader,  // The address of the user who uploaded the file
        string ipfsHash,           // The IPFS CID (unique hash of file)
        string fileName,           // Original name of the file
        uint256 fileSize,          // Size of the file in bytes
        uint256 timestamp,         // Time when the file was uploaded
        uint256 fileId             // Unique on-chain file ID
    );

    // Emitted when a file is deleted by its owner
    event FileDeleted(
        address indexed owner,     // Address of the file owner
        uint256 indexed fileId,    // ID of the file deleted
        string ipfsHash            // IPFS hash of the deleted file
    );

    // -----------------------------
    // 🔹 Data Structures
    // -----------------------------

    // Struct that holds all metadata about a file
    struct FileInfo {
        string ipfsHash;       // The IPFS content hash (CID)
        string fileName;       // The name of the file
        uint256 fileSize;      // File size in bytes
        address uploader;      // Address of the uploader
        uint256 timestamp;     // When the file was uploaded
        bool exists;           // Boolean flag to check if file exists
    }

    // -----------------------------
    // 🔹 State Variables
    // -----------------------------

    // Mapping of fileId → FileInfo
    mapping(uint256 => FileInfo) public files;

    // Mapping of user address → array of fileIds they uploaded
    mapping(address => uint256[]) public userFiles;

    // Mapping to check if an IPFS hash already exists (avoid duplicates)
    mapping(string => bool) public ipfsHashExists;

    // Total number of files currently stored
    uint256 public totalFiles;

    // Next file ID to be assigned
    uint256 public nextFileId;

    // -----------------------------
    // 🔹 Modifiers
    // -----------------------------

    // Ensures only the file owner can perform certain actions (like deletion)
    modifier onlyFileOwner(uint256 _fileId) {
        require(files[_fileId].exists, "File does not exist");
        require(files[_fileId].uploader == msg.sender, "Not the file owner");
        _;
    }

    // Ensures a file with given ID actually exists before executing the function
    modifier validFileId(uint256 _fileId) {
        require(files[_fileId].exists, "File does not exist");
        _;
    }

    // -----------------------------
    // 🔹 Upload File
    // -----------------------------

    /**
     * @dev Upload a file's metadata to the blockchain
     * @param _ipfsHash The IPFS hash of the uploaded file
     * @param _fileName The name of the file
     * @param _fileSize The size of the file in bytes
     */
    function uploadFile(
        string memory _ipfsHash,
        string memory _fileName,
        uint256 _fileSize
    ) external {
        // Validation checks to prevent invalid uploads
        require(bytes(_ipfsHash).length > 0, "IPFS hash cannot be empty");
        require(bytes(_fileName).length > 0, "File name cannot be empty");
        require(_fileSize > 0, "File size must be greater than 0");
        require(!ipfsHashExists[_ipfsHash], "File with this IPFS hash already exists");

        // Assign new fileId
        uint256 fileId = nextFileId;

        // Create new FileInfo and store in mapping
        files[fileId] = FileInfo({
            ipfsHash: _ipfsHash,
            fileName: _fileName,
            fileSize: _fileSize,
            uploader: msg.sender,
            timestamp: block.timestamp,
            exists: true
        });

        // Track this file under the uploader’s account
        userFiles[msg.sender].push(fileId);

        // Mark this IPFS hash as used
        ipfsHashExists[_ipfsHash] = true;

        // Increment counters for next file and total file count
        nextFileId++;
        totalFiles++;

        // Emit event for frontend and off-chain indexing
        emit FileUploaded(
            msg.sender,
            _ipfsHash,
            _fileName,
            _fileSize,
            block.timestamp,
            fileId
        );
    }

    // -----------------------------
    // 🔹 Delete File
    // -----------------------------

    /**
     * @dev Delete a file (only the owner can delete)
     * @param _fileId The ID of the file to delete
     */
    function deleteFile(uint256 _fileId) external onlyFileOwner(_fileId) {
        // Retrieve IPFS hash before deletion (for event)
        string memory ipfsHash = files[_fileId].ipfsHash;

        // Remove fileId from the user's file list
        uint256[] storage userFileList = userFiles[msg.sender];
        for (uint256 i = 0; i < userFileList.length; i++) {
            if (userFileList[i] == _fileId) {
                // Replace deleted ID with last element, then pop for gas efficiency
                userFileList[i] = userFileList[userFileList.length - 1];
                userFileList.pop();
                break;
            }
        }

        // Mark file as deleted and remove IPFS hash from active records
        ipfsHashExists[ipfsHash] = false;
        files[_fileId].exists = false;

        // Decrement total count
        totalFiles--;

        // Emit event for UI and tracking
        emit FileDeleted(msg.sender, _fileId, ipfsHash);
    }

    // -----------------------------
    // 🔹 Read Functions
    // -----------------------------

    /**
     * @dev Get file information by ID
     * @param _fileId The ID of the file
     * @return FileInfo struct containing file details
     */
    function getFile(uint256 _fileId)
        external
        view
        validFileId(_fileId)
        returns (FileInfo memory)
    {
        return files[_fileId];
    }

    /**
     * @dev Get all files uploaded by a specific user
     * @param _user The address of the user
     * @return Array of file IDs belonging to the user
     */
    function getUserFiles(address _user)
        external
        view
        returns (uint256[] memory)
    {
        return userFiles[_user];
    }

    /**
     * @dev Get the total number of files uploaded by a user
     * @param _user The address of the user
     * @return Number of files uploaded by the user
     */
    function getUserFileCount(address _user)
        external
        view
        returns (uint256)
    {
        return userFiles[_user].length;
    }

    /**
     * @dev Get file information for multiple files
     * @param _fileIds Array of file IDs
     * @return Array of FileInfo structs
     */
    function getFiles(uint256[] memory _fileIds)
        external
        view
        returns (FileInfo[] memory)
    {
        FileInfo[] memory result = new FileInfo[](_fileIds.length);

        // Loop through provided IDs and fill result with existing files
        for (uint256 i = 0; i < _fileIds.length; i++) {
            if (files[_fileIds[i]].exists) {
                result[i] = files[_fileIds[i]];
            }
        }

        return result;
    }

    /**
     * @dev Check if a file exists
     * @param _fileId The ID of the file
     * @return True if the file exists, false otherwise
     */
    function fileExists(uint256 _fileId)
        external
        view
        returns (bool)
    {
        return files[_fileId].exists;
    }

    /**
     * @dev Get contract statistics
     * @return totalFiles The total number of files stored
     * @return nextFileId The next available file ID
     */
    function getStats()
        external
        view
        returns (uint256, uint256)
    {
        return (totalFiles, nextFileId);
    }
}
