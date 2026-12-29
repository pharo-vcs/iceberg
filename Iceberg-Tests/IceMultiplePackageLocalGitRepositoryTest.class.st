Class {
	#name : 'IceMultiplePackageLocalGitRepositoryTest',
	#superclass : 'IceMultiplePackageRepositoryTest',
	#category : 'Iceberg-Tests-Git',
	#package : 'Iceberg-Tests',
	#tag : 'Git'
}

{ #category : 'utilities' }
IceMultiplePackageLocalGitRepositoryTest >> assertCheckoutIsRefused [
	"The branch 'other' changes the file 'changed'. No strategy may touch the image, the clone or the branches."

	| head reference contents |
	head := self repository head.
	reference := self workingCopy referenceCommit.
	contents := (self repository location / 'changed') contents.

	IceCheckoutStrategy allStrategies do: [ :each |
		self should: [ (self repository branchNamed: 'other') checkout: each ] raise: IceCheckoutConflictError.
		self assert: self repository head equals: head.
		self assert: self workingCopy referenceCommit equals: reference.
		self denyClassExists: 'IceGeneratedClassForTesting'.
		self assert: (self repository location / 'changed') contents equals: contents ]
]

{ #category : 'utilities' }
IceMultiplePackageLocalGitRepositoryTest >> commitFile: aString contents: contents [

	(self repository location / aString)
		ensureDelete;
		writeStreamDo: [ :stream | stream << contents ].
	self repository index addPath: (Path from: aString).
	^ self repository commitWithMessage: 'Change ' , aString
]

{ #category : 'utilities' }
IceMultiplePackageLocalGitRepositoryTest >> createOtherBranch [
	"Create the branch 'other', with a class and a change of the file 'changed', and come back to the first branch."

	| branch |
	self commitFile: 'kept' contents: 'committed'.
	self commitFile: 'deleted' contents: 'committed'.
	self commitFile: 'changed' contents: 'committed'.
	branch := self repository branch.
	self repository createBranch: 'other'.
	self workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: self packageName1 asSymbol.
	self commitFile: 'changed' contents: 'other'.
	branch checkout
]

{ #category : 'utilities' }
IceMultiplePackageLocalGitRepositoryTest >> editFile: aString [

	(self repository location / aString)
		ensureDelete;
		writeStreamDo: [ :stream | stream << 'edited' ]
]

{ #category : 'running' }
IceMultiplePackageLocalGitRepositoryTest >> newFixture [
	^ IceMultiplePackageFixture inGit
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutEndsAMergeInProgress [
	"Otherwise the next commit from the git command line would be a merge commit. As with git checkout, a bisect or a rebase in progress stays."

	| gitDirectory |
	self createOtherBranch.
	gitDirectory := self repository location / '.git'.
	(gitDirectory / 'rebase-merge') ensureCreateDirectory.
	#( 'MERGE_HEAD' 'BISECT_LOG' 'rebase-merge/onto' ) do: [ :each |
		(gitDirectory / each) writeStreamDo: [ :stream | stream << self repository headCommit id << String lf ] ].

	(self repository branchNamed: 'other') checkout.

	self deny: (gitDirectory / 'MERGE_HEAD') exists.
	#( 'BISECT_LOG' 'rebase-merge/onto' ) do: [ :each | self assert: (gitDirectory / each) exists ]
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutKeepsUncommittedFileChanges [

	| location stagedFiles |
	self createOtherBranch.
	location := self repository location.
	self editFile: 'kept'.
	self editFile: 'staged'.
	self repository addFilesToIndex: { 'staged' }.
	self editFile: 'untracked'.
	(location / 'deleted') delete.

	(self repository branchNamed: 'other') checkout.

	self assert: self repository branchName equals: 'other'.
	self assert: (location / 'changed') contents equals: 'other'.
	#( 'kept' 'staged' 'untracked' ) do: [ :each | self assert: (location / each) contents equals: 'edited' ].
	self deny: (location / 'deleted') exists.
	stagedFiles := ((LGitDiff of: self repository repositoryHandle)
		                diffTree: self repository headCommit libgitCommit tree toIndex: self repository repositoryHandle index;
		                yourself) files.
	self assertCollection: stagedFiles hasSameElements: #( 'staged' )
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutRefusesToOverwriteAStagedChangeThatIsNotOnTheDisk [

	| id |
	self createOtherBranch.
	self editFile: 'changed'.
	self repository addFilesToIndex: { 'changed' }.
	id := self repository repositoryHandle index writeTreeAndReturnOid hexString.
	(self repository location / 'changed')
		ensureDelete;
		writeStreamDo: [ :stream | stream << 'committed' ].

	self assertCheckoutIsRefused.
	self assert: self repository repositoryHandle index writeTreeAndReturnOid hexString equals: id
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutRefusesToOverwriteAnEditedFile [

	self createOtherBranch.
	self editFile: 'changed'.

	self assertCheckoutIsRefused
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutRefusesToReplaceADirectoryThatHoldsAnUntrackedFile [
	"In the branch 'other', the directory is a file."

	| branch |
	self createOtherBranch.
	branch := self repository branch.
	(self repository branchNamed: 'other') checkout.
	self commitFile: 'directory' contents: 'other'.
	branch checkout.
	(self repository location / 'directory') ensureCreateDirectory.
	self commitFile: 'directory/tracked' contents: 'committed'.
	self commitFile: '.gitignore' contents: 'ignored'.

	#( 'directory/untracked' 'directory/ignored' ) do: [ :each |
		| file |
		file := self repository location / each.
		self editFile: each.
		self assertCheckoutIsRefused.
		self assert: file contents equals: 'edited'.
		file delete ]
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutUnloadsPackageMissingFromClone [
	"Another image or the git command line can move the clone to a commit without a package that the image has."

	| commitWithoutPackage |
	commitWithoutPackage := self repository headCommit.
	self workingCopy addPackageNamed: 'IceMockPackage3'.
	self repository commitWithMessage: 'Add a package'.
	self repository setHead: commitWithoutPackage.

	commitWithoutPackage checkout.

	self denyPackageExists: 'IceMockPackage3'
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCheckoutUpdatesPackageMissingFromClone [
	"Another image or the git command line can move the clone to a commit without a package that the image has."

	| commitWithoutPackage commitWithoutClass |
	commitWithoutPackage := self repository headCommit.
	self workingCopy addPackageNamed: 'IceMockPackage3'.
	commitWithoutClass := self repository commitWithMessage: 'Add a package'.
	self workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: #IceMockPackage3.
	self repository commitWithMessage: 'Add a class'.
	self repository setHead: commitWithoutPackage.

	commitWithoutClass checkout.

	self denyClassExists: 'IceGeneratedClassForTesting'
]

{ #category : 'tests - checkout' }
IceMultiplePackageLocalGitRepositoryTest >> testCreateBranchRefusesToOverwriteAnEditedFile [

	| commit |
	self createOtherBranch.
	commit := (self repository branchNamed: 'other') commit.
	self editFile: 'changed'.

	self should: [ self repository createBranch: 'new' inCommit: commit ] raise: IceCheckoutConflictError.

	self assertCollection: (self repository localBranches collect: #name) hasSameElements: {
		self repository branchName.
		'other' }.
	self assert: (self repository location / 'changed') contents equals: 'edited'
]

{ #category : 'tests - commit' }
IceMultiplePackageLocalGitRepositoryTest >> testPackageIsNotAddedSinceACommitMissingFromClone [

	| commit missing |
	commit := self repository headCommit.
	missing := commit copy
		           id: '1234567890123456789012345678901234567890';
		           yourself.

	self assert: (self workingCopy isPackageNamed: 'IceMockPackage3' addedSince: { commit }).
	self deny: (self workingCopy isPackageNamed: 'IceMockPackage3' addedSince: { missing }).

	"An error in a commit of the clone is not a missing commit"
	(commit class newAnonymousSubclass
		 compile: 'includesPackageNamed: aName ^ NotFound signal: aName';
		 yourself) adoptInstance: missing.
	missing id: commit id.
	self should: [ self workingCopy isPackageNamed: 'IceMockPackage3' addedSince: { missing } ] raise: NotFound
]
