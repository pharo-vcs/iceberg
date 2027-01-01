Class {
	#name : 'IceGitMergeTest',
	#superclass : 'IceMergeTest',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'utilities' }
IceGitMergeTest >> assertFile: aString hasContents: contents mode: anInteger [

	| entry |
	entry := self repository headCommit entryByPath: aString.
	self assert: entry object contents asString equals: contents.
	self assert: entry fileMode value equals: anInteger
]

{ #category : 'utilities' }
IceGitMergeTest >> assertMergeKeepsUncommittedChanges: aBranch [

	| location |
	location := self repository location.
	self editFile: 'kept'.
	self editFile: 'untracked'.

	aBranch merge.

	self assertClassExists: 'IceGeneratedClassForTesting'.
	self assert: (location / 'changed') contents equals: 'other'.
	self deny: (location / 'removed/file') exists.
	#( 'kept' 'untracked' ) do: [ :each | self assert: (location / each) contents equals: 'edited' ].
	self assertCollection: self repository uncommittedFiles hasSameElements: #( 'kept' 'untracked' )
]

{ #category : 'utilities' }
IceGitMergeTest >> assertMergeOf: aBranch isRefusedAfterEditing: aString [
	"Neither the branch, nor the files, nor the image may change."

	| head reference file |
	head := self repository headCommit.
	reference := self workingCopy referenceCommit.
	file := self repository location / aString.
	self editFile: aString.

	self should: [ aBranch merge ] raise: IceCheckoutConflictError.

	self assert: self repository headCommit equals: head.
	self assert: self workingCopy referenceCommit equals: reference.
	self denyClassExists: 'IceGeneratedClassForTesting'.
	self assert: file contents equals: 'edited'.
	self assertCollection: self repository uncommittedFiles hasSameElements: { aString }
]

{ #category : 'utilities' }
IceGitMergeTest >> commitFile: aString contents: contents mode: anInteger [
	"Give the mode to the index, because the disk does not have the mode of a symbolic link, nor any mode on Windows."

	| path fileRef commit |
	path := Path from: aString.
	fileRef := self repository location resolve: path.
	fileRef parent ensureCreateDirectory.
	fileRef isSymlink ifTrue: [ fileRef delete ].
	fileRef ensureDelete.
	fileRef writeStreamDo: [ :stream | stream << contents ].
	self repository index
		addPath: path;
		storeMode: anInteger ofPath: path.
	commit := self repository commitWithMessage: 'Change ' , aString.
	"Have git write the mode to the disk, where the old one is a change that is not committed."
	self repository branch commit: commit.
	^ commit
]

{ #category : 'utilities' }
IceGitMergeTest >> commitOtherFile [
	"Make the branches diverge, so that the merge is not a fast-forward."

	| fileRef |
	fileRef := self repository location / 'other.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'other' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	^ self repository commitWithMessage: 'Other file'
]

{ #category : 'utilities' }
IceGitMergeTest >> createDivergingBranch [
	"Create the branch 'other', which changes the package and the file 'changed' and removes the only file of 'removed', then come back to the first branch and make it diverge. Answer the other branch."

	| other |
	other := self createIncomingBranch.
	self workingCopy createClass: 'IceGeneratedClassForTesting2' inPackage: self packageName1 asSymbol.
	self repository commitWithMessage: 'Diverge'.
	^ other
]

{ #category : 'utilities' }
IceGitMergeTest >> createIncomingBranch [
	"Create the branch 'other', which changes the package and the file 'changed' and removes the only file of 'removed', then come back to the first branch. Answer the other branch."

	| branch other |
	self workingCopy addPackageNamed: self packageName1.
	#( 'changed' 'kept' 'removed/file' ) do: [ :each | self commitFile: each contents: 'committed' mode: 8r100644 ].
	branch := self repository branch.
	self repository createBranch: 'other'.
	self workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: self packageName1 asSymbol.
	(self repository location / 'removed/file') delete.
	self repository index addPath: (Path from: 'removed/file').
	self commitFile: 'changed' contents: 'other' mode: 8r100644.
	other := self repository branch.
	branch checkout.
	^ other
]

{ #category : 'utilities' }
IceGitMergeTest >> editFile: aString [

	(self repository location / aString)
		ensureDelete;
		writeStreamDo: [ :stream | stream << 'edited' ]
]

{ #category : 'running' }
IceGitMergeTest >> newFixture [
	^ IceBasicRepositoryFixture inGit
]

{ #category : 'tests' }
IceGitMergeTest >> testConflictFile [
	| fileRef branchMaster branchRemove |
	
	fileRef := self repository location / 'conflicting.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'some contents' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'first commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'second-branch'.
	fileRef writeStreamDo: [ :stream | stream << 'some contents from second branch' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'change from second branch'.
	branchRemove := self repository branch.	
	
	branchMaster checkout.
	fileRef writeStreamDo: [ :stream | stream << 'some contents from first branch' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit from first branch'.	
	
	self should: [ branchRemove merge ] raise: IceMergeResolutionRequest
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testFastForwardKeepsUncommittedFileChanges [

	| other |
	other := self createIncomingBranch.

	self assertMergeKeepsUncommittedChanges: other.

	self assert: self repository headCommit equals: other commit
]

{ #category : 'tests' }
IceGitMergeTest >> testFastForwardOfADetachedHeadChangesNothing [

	| other head reference |
	other := self createIncomingBranch.
	head := self repository headCommit.
	reference := self workingCopy referenceCommit.
	head checkout.

	self should: [ other commit merge ] raise: IceNotInBranch.

	self assert: self repository headCommit equals: head.
	self assert: self workingCopy referenceCommit equals: reference.
	self denyClassExists: 'IceGeneratedClassForTesting'.
	self assertEmpty: self repository uncommittedFiles
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testFastForwardRefusesToOverwriteAnEditedFile [

	self assertMergeOf: self createIncomingBranch isRefusedAfterEditing: 'changed'
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeBinaryFileAdditionCreatesFileInWorkingCopy [
	| fileRef branchMaster newBranch |

	fileRef := self repository location / 'firstCommitFile'.
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'First commit'.	
	branchMaster := self repository branch.

	self repository checkoutBranch: 'add-file-branch'.
	newBranch := self repository branch.

	fileRef := self repository location / 'test-to-remove.bin'.

	fileRef binaryWriteStreamDo: [ :stream | stream nextPutAll: IceFileDefinitionTest bytesWithIlegalLeadingBytes ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'Add file'.
	

	branchMaster checkout.	
	self deny: fileRef exists.

	newBranch merge.
	self assert: fileRef exists.
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeCommitIgnoresTheFilesOfTheFinder [
	"macOS creates them in each directory that the user opens."

	| other |
	other := self createDivergingBranch.
	self editFile: 'removed/.DS_Store'.

	other merge.

	self assertClassExists: 'IceGeneratedClassForTesting'
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testMergeCommitKeepsTheFilesThatOnlyTheHeadHasInARemovedDirectory [
	"Both branches change the directory, so it is a conflict."

	| other merge |
	other := self createIncomingBranch.
	self commitFile: 'removed/new' contents: 'committed' mode: 8r100644.
	merge := IceMerge new
		         repository: self repository;
		         mergeCommit: other commit;
		         yourself.
	merge calculateChanges.
	merge conflictsDo: [ :conflict | conflict selectLeft ].

	merge updateHead.

	self assert: self repository headCommit isMergeCommit.
	self assert: (self repository location / 'removed/new') contents equals: 'committed'.
	self assertEmpty: self repository uncommittedFiles
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testMergeCommitKeepsUncommittedFileChanges [

	self assertMergeKeepsUncommittedChanges: self createDivergingBranch.

	self assert: self repository headCommit isMergeCommit
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testMergeCommitRefusesToDeleteAnUntrackedFileOfARemovedDirectory [

	self assertMergeOf: self createDivergingBranch isRefusedAfterEditing: 'removed/untracked'
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testMergeCommitRefusesToOverwriteAnEditedFile [

	self assertMergeOf: self createDivergingBranch isRefusedAfterEditing: 'changed'
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testMergeCommitRefusesToOverwriteAnEditedFileOfAPackageThatItWrites [
	"The merge does not change this file, but it writes the whole package."

	self assertMergeOf: self createDivergingBranch isRefusedAfterEditing: self packageName1 , '/package.st'
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testMergeCommitWithoutChangesKeepsUncommittedFileChanges [
	"The other branch reverts its own change, so the merge writes no file."

	| branch other |
	self commitFile: 'kept' contents: 'committed' mode: 8r100644.
	branch := self repository branch.
	self repository createBranch: 'other'.
	self commitFile: 'kept' contents: 'other' mode: 8r100644.
	self commitFile: 'kept' contents: 'committed' mode: 8r100644.
	other := self repository branch.
	branch checkout.
	self commitOtherFile.
	self editFile: 'kept'.

	other merge.

	self assert: self repository headCommit isMergeCommit.
	self assert: (self repository location / 'kept') contents equals: 'edited'.
	self assertCollection: self repository uncommittedFiles hasSameElements: #( 'kept' )
]

{ #category : 'tests - uncommitted files' }
IceGitMergeTest >> testMergeCommitWritesTheModesOfTheFiles [

	| branch other |
	OSPlatform current isWindows ifTrue: [ ^ self skip ].
	self commitFile: 'run.sh' contents: 'committed' mode: 8r100755.
	branch := self repository branch.
	self repository createBranch: 'other'.
	self commitFile: 'run.sh' contents: 'other' mode: 8r100755.
	other := self repository branch.
	branch checkout.
	self commitOtherFile.

	other merge.

	self assert: (self repository location / 'run.sh') isExecutable.
	self assertEmpty: self repository uncommittedFiles
]

{ #category : 'tests - file modes' }
IceGitMergeTest >> testMergeKeepsExecutePermission [

	| branchMaster newBranch scripts |
	OSPlatform current isWindows ifTrue: [ ^ self skip ].

	scripts := #( 'run.sh' 'new.sh' ) collect: [ :name | self repository location / name ].
	scripts first writeStreamDo: [ :stream | stream << 'base' ].
	scripts first permissions: (FileSystemPermission posixPermissions: 8r755).
	self repository index addPath: (Path from: 'run.sh').
	self repository commitWithMessage: 'First commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'scripts-branch'.
	newBranch := self repository branch.
	scripts do: [ :each |
		each writeStreamDo: [ :stream | stream << 'incoming' ].
		each permissions: (FileSystemPermission posixPermissions: 8r755).
		self repository index addPath: (Path from: each basename) ].
	self repository commitWithMessage: 'Change scripts'.

	branchMaster checkout.
	self commitOtherFile.
	newBranch merge.

	scripts do: [ :each |
		self assertFile: each basename hasContents: 'incoming' mode: 8r100755.
		self assert: each isExecutable ]
]

{ #category : 'tests - file modes' }
IceGitMergeTest >> testMergeKeepsExecutePermissionWhenDiskHasNone [
	"As on Windows, git does not read the modes of the files from the disk."

	| branchMaster newBranch |
	self repository repositoryHandle config setBoolean: 'core.filemode' to: false.
	self commitFile: 'scripts/run.sh' contents: 'base' mode: 8r100755.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'scripts-branch'.
	newBranch := self repository branch.
	self commitFile: 'scripts/run.sh' contents: 'incoming' mode: 8r100755.
	self commitFile: 'scripts/new.sh' contents: 'incoming' mode: 8r100755.

	branchMaster checkout.
	self commitOtherFile.
	newBranch merge.

	self assertFile: 'scripts/run.sh' hasContents: 'incoming' mode: 8r100755.
	self assertFile: 'scripts/new.sh' hasContents: 'incoming' mode: 8r100755.

	"The next commit is made from the index, which has to know the modes too"
	self commitFile: 'other.txt' contents: 'after the merge' mode: nil.
	self assertFile: 'scripts/new.sh' hasContents: 'incoming' mode: 8r100755
]

{ #category : 'tests - file modes' }
IceGitMergeTest >> testMergeKeepsModeChangedOnOneSide [
	"Git merges the mode of a file apart from its contents."

	| branchMaster newBranch |
	#( 'both.sh' 'ours.sh' 'theirs.sh' ) do: [ :each | self commitFile: each contents: 'base' mode: 8r100644 ].
	branchMaster := self repository branch.

	self repository checkoutBranch: 'scripts-branch'.
	newBranch := self repository branch.
	self commitFile: 'both.sh' contents: 'base' mode: 8r100755.
	self commitFile: 'ours.sh' contents: 'incoming' mode: 8r100644.
	self commitFile: 'theirs.sh' contents: 'base' mode: 8r100755.

	branchMaster checkout.
	self commitFile: 'both.sh' contents: 'current' mode: 8r100644.
	self commitFile: 'ours.sh' contents: 'base' mode: 8r100755.
	newBranch merge.

	self assertFile: 'both.sh' hasContents: 'current' mode: 8r100755.
	self assertFile: 'ours.sh' hasContents: 'incoming' mode: 8r100755.
	self assertFile: 'theirs.sh' hasContents: 'base' mode: 8r100755
]

{ #category : 'tests - file modes' }
IceGitMergeTest >> testMergeKeepsModeOfConflictingFile [

	| branchMaster incomingCommit |
	self commitFile: 'run.sh' contents: 'base' mode: 8r100644.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'scripts-branch'.
	incomingCommit := self commitFile: 'run.sh' contents: 'incoming' mode: 8r100755.

	branchMaster checkout.
	self commitFile: 'run.sh' contents: 'current' mode: 8r100644.

	[ incomingCommit merge ] on: IceMergeResolutionRequest do: [ :request |
		request merge conflictsDo: [ :conflict | conflict selectRight ].
		request resume: true ].

	self assertFile: 'run.sh' hasContents: 'current' mode: 8r100755
]

{ #category : 'tests - file modes' }
IceGitMergeTest >> testMergeKeepsSymbolicLinks [

	| branchMaster newBranch |
	self avoidSymbolicLinksOnWindows.
	self commitFile: 'link' contents: 'missing' mode: 8r120000.
	self commitFile: 'removed' contents: 'missing' mode: 8r120000.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'links-branch'.
	newBranch := self repository branch.
	self commitFile: 'link' contents: 'other missing' mode: 8r120000.
	self commitFile: 'new' contents: 'other.txt' mode: 8r120000.
	(self repository location / 'removed') delete.
	self repository index addPath: (Path from: 'removed').
	self repository commitWithMessage: 'Remove link'.

	branchMaster checkout.
	self commitOtherFile.
	newBranch merge.

	self assertFile: 'link' hasContents: 'other missing' mode: 8r120000.
	self assertFile: 'new' hasContents: 'other.txt' mode: 8r120000.
	self deny: (self repository headCommit fileSystem / 'removed') exists.
	self deny: (self repository location / 'missing') exists.

	"On Windows, git writes the links as text files"
	OSPlatform current isWindows ifTrue: [ ^ self ].
	self assert: (self repository location / 'link') isSymlink.
	self assert: (self repository location / 'new') isSymlink
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeOfInnessaryMergeCommit [
	| c1 c2 c3 c4 i1  fileRef|

	"When producing a merge, sometimes Github produces a merge commit that is not necessary. 
	This merge commit includes two commits that are also included in the chain of ancestors of the head.

	Initial state:

	(c4) <-- master
	 | 
	 |	
	 | 
	 v	 
	(c3) <--(i1) <-- incoming
	 |       |
	 v       |
	(c2)     |
	 |       |
	 v       |
	(c1) <----

	Expected State:
	
	(merge)--   <-- master
	 |       |
    |       |
	 v       |
	(c4)     | 
	 |       |
	 |       |	
	 |       | 
	 v       v	 
	(c3) <--(i1) <-- incoming
	 |       |
	 v       |
	(c2)     |
	 |       |
	 v       |
	(c1) <----
		
	"

	c1 := self repository commitWithMessage: 'C1'.
	
	fileRef := self repository location / 'c2.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'c2' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	c2 := self repository commitWithMessage: 'C2'.

	fileRef := self repository location / 'c3.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'c3' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	c3 := self repository commitWithMessage: 'C3'.

	fileRef := self repository location / 'c4.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'c4' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	c4 := self repository commitWithMessage: 'C4'.

	c3 checkout.
	self repository checkoutBranch: 'incoming'.

	i1 := self repository
		commitIndexWithMessage: 'Merge'
		andParents: {c3. c1}.
	
	self repository checkoutBranch: 'master'.
	
	i1 merge. 
	
	self assert: self repository branch commit ancestors equals: { c4. i1 }.
	self assert: self repository branch commit comment equals: 'Merge ' , i1 id.

]

{ #category : 'tests' }
IceGitMergeTest >> testMergeTextFileAdditionCreatesFileInWorkingCopy [
	| fileRef branchMaster newBranch |

	fileRef := self repository location / 'firstCommitFile'.
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'First commit'.	
	branchMaster := self repository branch.

	self repository checkoutBranch: 'add-file-branch'.
	newBranch := self repository branch.

	fileRef := self repository location / 'test-to-remove.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'Add file'.
	

	branchMaster checkout.	
	self deny: fileRef exists.

	newBranch merge.
	self assert: fileRef exists.
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeWithDirectoryRemovedOnOneBranchButNotOtherCausesConflict [
	| fileRef otherFileRef branchMaster branchRemove |
	
	fileRef := self repository location / 'directoryToRemove' / 'test-to-remove.txt'.
	fileRef parent ensureCreateDirectory.
	fileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'first commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'remove-branch'.
	fileRef ensureDelete.
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit removed file'.
	branchRemove := self repository branch.	
	
	branchMaster checkout.
	otherFileRef := self repository location / 'directoryToRemove' / 'other-test-to-remove.txt'.
	otherFileRef parent ensureCreateDirectory.
	otherFileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	self repository index addPath: (otherFileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit 2nd file'.	

	self should: [ branchRemove merge ] raise: IceMergeResolutionRequest
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeWithDirectoryRemovedWithFastForward [
	| fileRef branchMaster branchRemove |
	
	fileRef := self repository location / 'directoryToRemove' / 'test-to-remove.txt'.
	fileRef parent ensureCreateDirectory.
	fileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'first commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'remove-branch'.
	fileRef ensureDelete.
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit removed file'.
	branchRemove := self repository branch.	
	
	branchMaster checkout.
	branchRemove merge.
	
	self deny: fileRef parent exists
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeWithDirectoryRemovedWithMerge [
	| fileRef otherFileRef branchMaster branchRemove |
	
	fileRef := self repository location / 'directoryToRemove' / 'test-to-remove.txt'.
	fileRef parent ensureCreateDirectory.
	fileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'first commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'remove-branch'.
	fileRef ensureDelete.
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit removed file'.
	branchRemove := self repository branch.	
	
	branchMaster checkout.
	otherFileRef := self repository location / 'other-test-to-remove.txt'.
	otherFileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	self repository index addPath: (otherFileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit 2nd file'.	
	
	branchRemove merge.
	
	self assert: otherFileRef exists.
	self deny: fileRef parent exists.
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeWithEmptyIncomingCommitCreatesMergeCommit [
	| incomingBranch |

	self repository checkoutBranch: 'master'.	
	self repository workingCopy project: self repository newUnbornProject.
	self repository commitWithMessage: 'Remove project file'.

	self repository checkoutBranch: 'localBranch'.
	self repository workingCopy project: (IceBasicProject onRepository: self repository withSourceDirectory: '').
	self repository commitWithMessage: 'commit project file'.
	incomingBranch := self repository branch.
	
	self repository checkoutBranch: 'master'.	
	self repository workingCopy project: (IceBasicProject onRepository: self repository withSourceDirectory: '').
	self repository commitWithMessage: 'second commit in master'.

	incomingBranch merge.
		
	self assert: self repository workingCopy referenceCommit comment equals: 'Merge ' , incomingBranch commit id
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeWithFileRemovedWithFastForward [
	| fileRef branchMaster branchRemove |
	
	fileRef := self repository location / 'test-to-remove.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'first commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'remove-branch'.
	fileRef ensureDelete.
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit removed file'.
	branchRemove := self repository branch.	
	
	branchMaster checkout.
	branchRemove merge.
	
	self deny: fileRef exists
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeWithFileRemovedWithMerge [
	| fileRef otherFileRef branchMaster branchRemove |
	
	fileRef := self repository location / 'test-to-remove.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'first commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'remove-branch'.
	fileRef ensureDelete.
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit removed file'.
	branchRemove := self repository branch.	
	
	branchMaster checkout.
	otherFileRef := self repository location / 'other-test-to-remove.txt'.
	otherFileRef writeStreamDo: [ :stream | stream << 'to-remove' ].
	self repository index addPath: (otherFileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit 2nd file'.	
	
	branchRemove merge.
	
	self assert: otherFileRef exists.
	self deny: fileRef exists.
]

{ #category : 'tests' }
IceGitMergeTest >> testMergeWithMissingProjectFile [
	| incomingBranch fileRef |

	self repository checkoutBranch: 'master'.	
	self repository commitWithMessage: 'Initial Commit'.

	self repository checkoutBranch: 'localBranch'.
	self repository workingCopy project: self repository newUnbornProject.
	fileRef := self repository location / 'test1.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'test1' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'committing something'.
	incomingBranch := self repository branch.
	
	self repository checkoutBranch: 'master'.	
	self repository workingCopy project: (IceBasicProject onRepository: self repository withSourceDirectory: '').
	fileRef := self repository location / 'test2.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'test2' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'second commit in master'.

	incomingBranch merge.
		
	self assert: self repository workingCopy referenceCommit comment equals: 'Merge ' , incomingBranch commit id
]

{ #category : 'tests' }
IceGitMergeTest >> testRefusedFastForwardNamesTheEditedFile [

	| other |
	other := self createIncomingBranch.
	self editFile: 'changed'.

	self should: [ other merge ] raise: IceCheckoutConflictError withExceptionDo: [ :error | self assert: error messageText equals: 'The merge would overwrite uncommitted changes of changed' ]
]

{ #category : 'tests' }
IceGitMergeTest >> testResolveConflictInFileCreatesCorrectMergeCommit [
	| fileRef branchMaster conflictingCommit baseCommit |
	
	fileRef := self repository location / 'conflicting.txt'.
	fileRef writeStreamDo: [ :stream | stream << 'some contents' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'first commit'.
	branchMaster := self repository branch.

	self repository checkoutBranch: 'second-branch'.
	fileRef writeStreamDo: [ :stream | stream << 'some contents from second branch' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'change from second branch'.
	conflictingCommit := self repository branch commit.
	
	branchMaster checkout.
	fileRef writeStreamDo: [ :stream | stream << 'some contents from first branch' ].
	self repository index addPath: (fileRef relativeTo: self repository location).
	self repository commitWithMessage: 'commit from first branch'.
	baseCommit := branchMaster commit.
	
	[ conflictingCommit merge ]
		on: IceMergeResolutionRequest
		do: [ :request | 
			request merge conflictsDo: [ :c | c selectLeft ].
			request resume: true ].
		
	self assert: (self repository headCommit ancestors includes: baseCommit).
	self assert: (self repository headCommit ancestors includes: conflictingCommit).
	
	self assert: (self repository headCommit fileSystem / 'conflicting.txt') contents equals: 'some contents from second branch'
]
