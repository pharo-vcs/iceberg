Class {
	#name : 'IceMergeTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'mockPackageNames'
	],
	#category : 'Iceberg-Tests-Common',
	#package : 'Iceberg-Tests',
	#tag : 'Common'
}

{ #category : 'testing' }
IceMergeTest class >> isAbstract [

	^ self == IceMergeTest
]

{ #category : 'running' }
IceMergeTest >> addFile [
	"Change the current branch, but not its code."

	self repository location / 'notes.txt' writeStreamDo: [ :stream | stream << 'ours' ].
	self repository index addPath: 'notes.txt' asFileReference path
]

{ #category : 'asserting' }
IceMergeTest >> assertMergeOf: baseBlock ours: oursBlock theirs: theirsBlock [
	"Resolving all the conflicts with one version gives this version, since the other one changed nothing else.
	The image can have any of the two versions before the merge."

	| commits |
	commits := self commitBase: baseBlock ours: oursBlock theirs: theirsBlock.
	{
		(#selectRight -> commits first).
		(#selectLeft -> commits second) } do: [ :choice |
		commits do: [ :imageCommit |
			| merged |
			merged := self
				          merge: commits second
				          into: commits first
				          imageAt: imageCommit
				          resolvingWith: [ :conflict | conflict perform: choice key ].
			self assert: merged isMergeCommit.
			self
				assert: (self definitionsIn: (merged snapshotFor: (self repository packageNamed: self packageName1)))
				equals: (self definitionsIn: (choice value snapshotFor: (self repository packageNamed: self packageName1))).
			self assertWorkingCopyIsAt: merged ] ]
]

{ #category : 'asserting' }
IceMergeTest >> assertMergeOf: baseBlock packageRemovedByTheirsAndChangedBy: oursBlock [
	"Keeping the package keeps all of it, also what did not change."

	| commits merged |
	commits := self commitBase: baseBlock ours: oursBlock theirs: [ self removePackageFiles ].
	merged := self merge: commits second into: commits first resolvingWith: [ :conflict | conflict selectRight ].
	self
		assert: (self definitionsIn: (merged snapshotFor: (self repository packageNamed: self packageName1)))
		equals: (self definitionsIn: (commits first snapshotFor: (self repository packageNamed: self packageName1))).
	self assertWorkingCopyIsAt: merged.

	self assertPackageIsRemovedIn:
		(self merge: commits second into: commits first resolvingWith: [ :conflict | conflict selectLeft ])
]

{ #category : 'asserting' }
IceMergeTest >> assertPackageIsRemovedIn: aCommit [

	self deny: (aCommit includesPackageNamed: self packageName1).
	self deny: (self packageOrganizer hasPackage: self packageName1).
	self deny: (self repository location / self packageName1) exists.
	self deny: self workingCopy isModified
]

{ #category : 'asserting' }
IceMergeTest >> assertWorkingCopyIsAt: aCommit [
	"The image and the files have what the commit has. The files can have other line endings than the commit, since git converts them on Windows."

	| committedDirectory directory |
	self
		assert: (self definitionsIn: (MCPackage named: self packageName1) snapshot)
		equals: (self definitionsIn: (aCommit snapshotFor: (self repository packageNamed: self packageName1))).

	committedDirectory := aCommit fileSystem / self packageName1.
	directory := self repository location / self packageName1.
	self assertCollection: directory childNames hasSameElements: committedDirectory childNames.
	directory files do: [ :file |
		self assert: file contents withUnixLineEndings equals: (committedDirectory / file basename) contents withUnixLineEndings ].

	(self workingCopy packageNamed: self packageName1) beDirty.
	self workingCopy refreshDirtyPackages.
	self deny: self workingCopy isModified
]

{ #category : 'running' }
IceMergeTest >> commitBase: baseBlock ours: oursBlock theirs: theirsBlock [
	"Answer the commits of the current branch and of the incoming one.
	I use the code of the image, since the Ring working copy of the other tests does not have the comments and the class sides."

	| base ours |
	self createMockPackages.
	self repository workingCopy: (IceWorkingCopy fromWorkingCopy: self workingCopy).
	self workingCopy addPackageNamed: self packageName1.
	base := self commitChange: baseBlock.
	ours := self commitChange: oursBlock.
	(self repository createBranch: 'theirs' inCommit: base) checkout.
	^ {
		  ours.
		  (self commitChange: theirsBlock) }
]

{ #category : 'running' }
IceMergeTest >> commitChange: aBlock [

	aBlock value.
	(self workingCopy packageNamed: self packageName1) beDirty.
	^ self repository commitWithMessage: 'Change of the package'
]

{ #category : 'running' }
IceMergeTest >> createMockPackages [
	"The test removes its packages with all their classes at its end, so the image must not have any of them before."

	| packageNames |
	packageNames := {
		                self packageName1.
		                self packageName2 }.
	self assertEmpty: (packageNames select: [ :each | self packageOrganizer hasPackage: each ]).
	self assertEmpty:
		(#( IcebergMockMergedClass IcebergMockOtherClass ) select: [ :each | self class environment includesKey: each ]).

	mockPackageNames := packageNames.
	mockPackageNames do: [ :each | self packageOrganizer ensurePackage: each ]
]

{ #category : 'asserting' }
IceMergeTest >> definitionsIn: aSnapshot [

	^ aSnapshot definitions asSet
]

{ #category : 'running' }
IceMergeTest >> makeExtensionMethods [
	"The merged package extends a class of a package that is not in the repository."

	| class protocol |
	class := self makeOtherMockClass: [ :builder | builder package: self packageName2 ].
	protocol := '*' , self packageName1.
	{
		class.
		class class } do: [ :each |
			each
				compile: 'unchanged ^ 1' classified: protocol;
				compile: 'changed ^ 1' classified: protocol ]
]

{ #category : 'running' }
IceMergeTest >> makeMockClass: aBlock [
	"The builder starts from an empty definition, so the block gives all that is not empty."

	^ self class classInstaller make: [ :builder |
		  builder
			  name: #IcebergMockMergedClass;
			  package: self packageName1.
		  aBlock value: builder ]
]

{ #category : 'running' }
IceMergeTest >> makeMockClassWithMethods: aBlock [

	(self makeMockClass: aBlock)
		compile: 'unchanged ^ 1' classified: 'accessing';
		compile: 'changed ^ 1' classified: 'accessing'.
	self mockClass class
		compile: 'unchanged ^ 1' classified: 'accessing';
		compile: 'changed ^ 1' classified: 'accessing'
]

{ #category : 'running' }
IceMergeTest >> makeOtherMockClass: aBlock [
	"The class is in the merged package. The block can put it in the second package, which is not in the repository."

	^ self class classInstaller make: [ :builder |
		  builder
			  name: #IcebergMockOtherClass;
			  package: self packageName1.
		  aBlock value: builder ]
]

{ #category : 'running' }
IceMergeTest >> merge: theirs into: ours imageAt: aCommit resolvingWith: aBlock [
	"Answer the commit of the merge. Before the merge, the image has the version of aCommit."

	| branch |
	branch := self repository createBranch: 'merge' , self repository localBranches size asString inCommit: aCommit.
	branch checkout.
	self assertWorkingCopyIsAt: aCommit.
	branch commit: ours.
	[ self workingCopy mergeCommit: theirs ]
		on: IceMergeResolutionRequest
		do: [ :request |
			request merge conflictsDo: aBlock.
			request resume: true ].
	^ self repository headCommit
]

{ #category : 'running' }
IceMergeTest >> merge: theirs into: ours resolvingWith: aBlock [

	^ self merge: theirs into: ours imageAt: ours resolvingWith: aBlock
]

{ #category : 'running' }
IceMergeTest >> mergeIncoming: theirsBlock into: baseBlock afterLoading: aBlock [
	"Merge a change that the image cannot load, because of code of another package. The load must warn, and the working copy must not hide that the image is not at the commit."

	| commits hasWarned |
	commits := self commitBase: baseBlock ours: [ self addFile ] theirs: theirsBlock.
	(self repository branchNamed: 'master') checkout.
	aBlock value.

	hasWarned := false.
	[ self merge: commits second into: commits first resolvingWith: [ :conflict | self fail ] ]
		on: Warning
		do: [ :warning |
			hasWarned := true.
			warning resume ].
	self assert: hasWarned.
	self assert: self workingCopy isModified
]

{ #category : 'running' }
IceMergeTest >> mockClass [

	^ self class environment at: #IcebergMockMergedClass
]

{ #category : 'running' }
IceMergeTest >> otherMockClass [

	^ self class environment at: #IcebergMockOtherClass
]

{ #category : 'running' }
IceMergeTest >> removeExtensionMethods [

	self removeExtensionMethodsOf: self otherMockClass.
	self removeExtensionMethodsOf: self otherMockClass class
]

{ #category : 'running' }
IceMergeTest >> removeExtensionMethodsOf: aClass [

	#( changed unchanged ) do: [ :each | aClass removeSelector: each ]
]

{ #category : 'running' }
IceMergeTest >> removePackageFiles [
	"Remove the package from the current branch, but not from the image."

	(self repository location / self packageName1) ensureDeleteAll.
	self repository index addPath: self packageName1 asFileReference path
]

{ #category : 'running' }
IceMergeTest >> tearDown [
	"I remove the packages by name, since a merge can unload a package and load it again."

	mockPackageNames ifNotNil: [ mockPackageNames do: [ :each | self packageOrganizer removePackage: each ] ].
	super tearDown
]

{ #category : 'tests - merge conflicts' }
IceMergeTest >> testFastForwardApplyChangesCorrectly [

	"This is a Ring working copy"
	| initialCommit change1Commit newProject |
	newProject := IceBasicProject onRepository: self repository.
	newProject sourceDirectory: 'src'.
	self repository workingCopy project: newProject.
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: self packageName1 asSymbol.
	initialCommit := self repository commitWithMessage: 'First commit'.

	self repository createBranch: 'change1' inCommit: initialCommit.
	self repository workingCopy createClass: 'IceGeneratedClassForTesting2' inPackage: self packageName1 asSymbol.
	change1Commit := self repository commitWithMessage: 'Change 1'.

	self repository unload.
	
	(self repository branchNamed: 'master') checkout.

	self repository workingCopy mergeCommit: change1Commit.
	
	self assert: self repository headCommit equals: change1Commit.
	self assert: (self repository workingCopy environment ask includesClassNamed: #IceGeneratedClassForTesting2)
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testImageAndHeadBehindMergeCommitShouldMergeInImageAndAdvanceHead [

	"If the image and HEAD are behind the commit to merge, we need to advance HEAD and update the image so they correspond.
	
	(c2)  -  mergeCommit
	 |
	 v
	(c1)  -  HEAD commit / Image reference commit
	
	expected
	
	(c2)  -  HEAD commit / Image reference commit
	 |
	 v
	(c1) 
	
	(arrows meaning parent)
	"
	| headCommit mergeCommit |
	
	self workingCopy addPackageNamed: self packageName1.
	self workingCopy addPackageNamed: self packageName2.
	headCommit := self repository commitWithMessage: 'First commit'.

	self workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	mergeCommit := mergeCommit := self repository commitWithMessage: 'Change 1'.
	
	((self repository branchNamed: 'master') commit: headCommit) checkout.

	self assert: self repository headCommit equals: headCommit.
	self assert: mergeCommit parent equals: headCommit.
	self assert: mergeCommit parent equals: self workingCopy referenceCommit.
	self assert: self workingCopy isModified not.
	
	self workingCopy mergeCommit: mergeCommit.
	
	self assert: self repository headCommit equals: mergeCommit.
	self assert: self workingCopy referenceCommit equals: mergeCommit.
	self assert: self workingCopy isModified not.
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testImageAndHeadInverseMergeDivergingCommitShouldCreateMergeCommitAdvanceHeadAndImage [

	"If we want to merge the image into the head commit the usual thing would be to:
	  - checkout HEAD in the image
	  - do a normal merge.
	However, that would require lots of manual operations. Instead, we need to do an *Inverse merge*.
	We merge the changes from HEAD into the image, and create a merge commit with reverted parents into HEAD.
	Then we just need to update HEAD.
	
	(c2)  -  HEAD commit   (c3) - merge commit / Image reference commit
	 |                      |
	 v                      |
	(c1) <-------------------
	
	expected
	
	(c4) -  HEAD commit / Image reference commit
	 |--------
    |       |
	 v       v
	(c2)    (c3)
	 |       |
	 v       |
	(c1) <---- 
	
	(arrows meaning parent)
	"
	| headCommit mergeCommit mergeBaseCommit |
	
	self workingCopy addPackageNamed: self packageName1.
	self workingCopy addPackageNamed: self packageName2.
	mergeBaseCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy
		createClass: 'IceClassInHead'
		inPackage: self packageName1 asSymbol.
	headCommit := self repository commitWithMessage: 'Change 1'.
	
	((self repository branchNamed: 'master') commit: mergeBaseCommit) checkout.

	self repository workingCopy
		createClass: 'IceClassToMerge'
		inPackage: self packageName1 asSymbol.
	mergeCommit := self repository commitWithMessage: 'Change 2'.
	(self repository branchNamed: 'master') commit: headCommit.

	self assert: self repository workingCopy referenceCommit equals: mergeCommit.
	self assert: self repository headCommit equals: headCommit.
	self assert: self repository headCommit parent equals: mergeBaseCommit.
	self assert: mergeCommit parent equals: mergeBaseCommit.
	self assert: self repository workingCopy isModified not.
	
	self repository workingCopy mergeCommit: mergeCommit.
	
	self assert: self repository headCommit parent equals: headCommit.
	self assert: self repository workingCopy referenceCommit equals: self repository headCommit.
	self assert: self repository headCommit ancestors size equals: 2.
	self assert: (self repository headCommit ancestors includes: mergeCommit).
	self assert: self repository workingCopy isModified not.
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testImageAndHeadMergeDivergingCommitShouldCreateMergeCommitAdvanceHeadAndImage [

	"If the image and HEAD diverted from the merge commit, we need to create a merge commit and advance both HEAD and the image to it.
	The case with no conflicts should do the merge automatically.
	The merge commmit should have two parents. The first parent should be HEAD.
	
	(c2)  -  HEAD commit / Image reference commit   (c3) - merge commit
	 |                                               |
	 v                                               |
	(c1) <--------------------------------------------
	
	expected
	
	(c4) -  HEAD commit / Image reference commit
	 |--------
    |       |
	 v       v
	(c2)    (c3)
	 |       |
	 v       |
	(c1) <---- 
	
	(arrows meaning parent)
	"
	| headCommit mergeCommit mergeBaseCommit |
	
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	mergeBaseCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	mergeCommit := self repository commitWithMessage: 'Change 1'.
	
	((self repository branchNamed: 'master') commit: mergeBaseCommit) checkout.

	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting2'
		inPackage: self packageName1 asSymbol.
	headCommit := self repository commitWithMessage: 'Change 2'.

	self assert: self repository headCommit equals: self repository workingCopy referenceCommit.
	self assert: self repository headCommit equals: headCommit.
	self assert: self repository headCommit parent equals: mergeBaseCommit.
	self assert: mergeCommit parent equals: mergeBaseCommit.
	self deny: self repository workingCopy isModified.
	
	self repository workingCopy mergeCommit: mergeCommit.
	
	self assert: self repository headCommit parent equals: headCommit.
	self assert: self repository workingCopy referenceCommit equals: self repository headCommit.
	self assert: self repository headCommit ancestors size equals: 2.
	self assert: (self repository headCommit ancestors includes: mergeCommit).
	self deny: self repository workingCopy isModified.
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testImageBehindHeadShouldOnlyMergeInImage [

	"If the image is behind HEAD and we want to merge HEAD we need to update the image to be in HEAD.
	
	(c2)  -  HEAD commit / merge commit
	 |
	 v
	(c1)  -  Image reference commit
	
	expected
	
	(c2)  -  HEAD commit / Image reference commit
	 |
	 v
	(c1) 
	
	(arrows meaning parent)
	"
	| referenceCommit headCommit mergeCommit |
	
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	referenceCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	headCommit := mergeCommit := self repository commitWithMessage: 'Change 1'.
	
	referenceCommit adopt.

	self assert: self repository headCommit equals: headCommit.
	self assert: headCommit equals: mergeCommit.
	self assert: headCommit parent equals: self repository workingCopy referenceCommit.
	
	"Experimental issue. If we merge and we have dirty package we should just resume"
	[self repository workingCopy mergeCommit: mergeCommit]
		on: Warning
		do: #resume.
	
	self assert: self repository headCommit equals: headCommit.
	self assert: headCommit equals: self repository workingCopy referenceCommit.
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testMergeAheadImageCommitShouldFastForwardHEAD [

	"If the image corresponds to the head commit and the commit we want to merge is in the history of the head commit, the merge should be ignored.
	
	(c2)  -  merge commit / Image reference commit
	 |
	 v
	(c1)  -  HEAD commit

	expected:
	
	(c2)  -  HEAD commit / Image reference commit
	 |
	 v
	(c1)
	
	(arrows meaning parent)
	"
	| headCommit mergeCommit |
	
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	mergeCommit := self repository commitWithMessage: 'Change 1'.

	self repository branch commit: headCommit.

	self assert: headCommit equals: self repository workingCopy referenceCommit parent.
	self assert: self repository workingCopy referenceCommit equals: mergeCommit.
	self assert: self repository workingCopy isModified not.
	
	self repository workingCopy mergeCommit: mergeCommit.
	
	self assert: self repository headCommit equals: mergeCommit.
	self assert: self repository workingCopy referenceCommit equals: mergeCommit.
	self assert: self repository workingCopy isModified not.
]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeChangesInBothSidesOfSameClassKeepsThem [

	| commits merged |
	commits := self
		           commitBase: [ self makeMockClass: [ :builder | ] ]
		           ours: [ self makeMockClass: [ :builder | builder slots: #( ours ) ] ]
		           theirs: [ self makeMockClass: [ :builder | builder classSlots: #( theirClassSide ) ] ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict | self fail ].

	self assertWorkingCopyIsAt: merged.
	self assert: self mockClass slotNames asArray equals: #( ours ).
	self assert: self mockClass class slotNames asArray equals: #( theirClassSide )
]

{ #category : 'tests - merge conflicts' }
IceMergeTest >> testMergeChangesInDifferentClassesButSamePackageCausesNoConflicts [

	"This is a Ring working copy"
	| initialCommit change1Commit change2Commit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	initialCommit := self repository commitWithMessage: 'First commit'.

	self repository createBranch: 'change1' inCommit: initialCommit.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	change1Commit := self repository commitWithMessage: 'Change 1'.

	self repository unload.
	self repository createBranch: 'change2' inCommit: initialCommit.
	self repository head checkout.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting2'
		inPackage: self packageName1 asSymbol.
	change2Commit := self repository commitWithMessage: 'Change 2'.
	
	(self repository branchNamed: 'change1') checkout.
	
	self repository workingCopy mergeCommit: change2Commit.
	
	self assert: self repository headCommit isMergeCommit.
	self assert: (self repository headCommit ancestors includes: change1Commit).
	self assert: (self repository headCommit ancestors includes: change2Commit).
]

{ #category : 'tests - merge conflicts' }
IceMergeTest >> testMergeChangesInDifferentMethodsButSameClassCausesNoConflicts [

	"This is a Ring working copy"
	| initialCommit change1Commit change2Commit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	initialCommit := self repository commitWithMessage: 'First commit'.

	self repository createBranch: 'change1' inCommit: initialCommit.
	self repository workingCopy
		createMethod: 'test ^ 1' inClass: 'IceGeneratedClassForTesting' asSymbol.
	change1Commit := self repository commitWithMessage: 'Change 1'.

	self repository unload.
	self repository createBranch: 'change2' inCommit: initialCommit.
	self repository head checkout: IceCheckoutAllPackages new.
	self repository workingCopy
		createMethod: 'test2 ^ 2' inClass: 'IceGeneratedClassForTesting' asSymbol.
	change2Commit := self repository commitWithMessage: 'Change 2'.
	
	(self repository branchNamed: 'change1') checkout.
	
	self repository workingCopy mergeCommit: change2Commit.
	
	self assert: self repository headCommit isMergeCommit.
	self assert: (self repository headCommit ancestors includes: change1Commit).
	self assert: (self repository headCommit ancestors includes: change2Commit).
]

{ #category : 'tests - merge conflicts' }
IceMergeTest >> testMergeChangesInDifferentPackagesCausesNoConflicts [

	"This is a Ring working copy"
	| initialCommit change1Commit change2Commit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	initialCommit := self repository commitWithMessage: 'First commit'.

	self repository createBranch: 'change1' inCommit: initialCommit.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	change1Commit := self repository commitWithMessage: 'Change 1'.

	self repository unload.
	self repository createBranch: 'change2' inCommit: initialCommit.
	self repository head checkout.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting2'
		inPackage: self packageName2 asSymbol.
	change2Commit := self repository commitWithMessage: 'Change 2'.
	
	self repository unload.
	(self repository branchNamed: 'change1') checkout.
	
	self repository workingCopy mergeCommit: change2Commit.
	
	self assert: self repository headCommit isMergeCommit.
	self assert: (self repository headCommit ancestors includes: change1Commit).
	self assert: (self repository headCommit ancestors includes: change2Commit).
]

{ #category : 'tests - merge conflicts' }
IceMergeTest >> testMergeChangesInSameClassesSamePackageCausesConflicts [

	"This is a Ring working copy"
	| initialCommit change1Commit change2Commit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	initialCommit := self repository commitWithMessage: 'First commit'.

	self repository createBranch: 'change1' inCommit: initialCommit.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol
		with: [ :class | class superclass name: 'ASuperclass' ].
	change1Commit := self repository commitWithMessage: 'Change 1'.

	self repository unload.
	self repository createBranch: 'change2' inCommit: initialCommit.
	self repository head checkout.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol
		with: [ :class | class superclass name: 'ADifferentSuperclass' ].
	change2Commit := self repository commitWithMessage: 'Change 2'.
	
	(self repository branchNamed: 'change1') checkout.
	self should: [self repository workingCopy mergeCommit: change2Commit] raise: IceMergeResolutionRequest
]

{ #category : 'tests - merge conflicts' }
IceMergeTest >> testMergeChangesInSameMethodSameClassSamePackageCausesConflicts [

	"This is a Ring working copy"
	| initialCommit change1Commit change2Commit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	self repository workingCopy
		createMethod: 'test ^ 1' inClass: 'IceGeneratedClassForTesting' asSymbol.
	initialCommit := self repository commitWithMessage: 'First commit'.

	self repository createBranch: 'change1' inCommit: initialCommit.
	self repository workingCopy
		createMethod: 'test ^ 2' inClass: 'IceGeneratedClassForTesting' asSymbol.
	change1Commit := self repository commitWithMessage: 'Change 1'.

	self repository unload.
	self repository createBranch: 'change2' inCommit: initialCommit.

	self repository head checkout: IceCheckoutAllPackages new.
	self repository workingCopy
		createMethod: 'test ^ 3' inClass: 'IceGeneratedClassForTesting' asSymbol.
	change2Commit := self repository commitWithMessage: 'Change 2'.
	
	(self repository branchNamed: 'change1') checkout.
	self should: [self repository workingCopy mergeCommit: change2Commit] raise: IceMergeResolutionRequest
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeClassReplacedByTraitKeepsSubclassOfAnotherPackage [

	self
		mergeIncoming: [
			self mockClass removeFromSystem.
			(self makeMockClass: [ :builder | builder beTrait ]) compile: 'added ^ 1' classified: 'accessing' ]
		into: [ self makeMockClassWithMethods: [ :builder |  ] ]
		afterLoading: [
			self makeOtherMockClass: [ :builder |
				builder
					package: self packageName2;
					superclass: self mockClass ] ].

	self deny: self mockClass isTrait.
	self assert: self otherMockClass superclass identicalTo: self mockClass.
	self assertCollection: self mockClass localSelectors hasSameElements: #( changed unchanged ).
	self assertCollection: self mockClass class localSelectors hasSameElements: #( changed unchanged )
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeClassReplacedByTraitWithFewerMethods [
	"The image loads again the method that did not change, and not the ones that the trait does not have."

	| commits merged |
	commits := self
		           commitBase: [ self makeMockClassWithMethods: [ :builder | ] ]
		           ours: [ self mockClass compile: 'added ^ 2' classified: 'accessing' ]
		           theirs: [
			           self mockClass removeFromSystem.
			           (self makeMockClass: [ :builder | builder beTrait ]) compile: 'unchanged ^ 1' classified: 'accessing' ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict | conflict selectLeft ].

	self assertWorkingCopyIsAt: merged.
	self assert: self mockClass isTrait.
	self assertCollection: self mockClass localSelectors hasSameElements: #( added unchanged ).
	self assertEmpty: self mockClass class localSelectors
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeClassReplacedByTraitWithItsSubclass [
	"The incoming version makes the subclass a user of the trait, so nothing keeps the old class.
	The subclass and its instances keep their values."

	<ignoreNotImplementedSelectors: #( added shared )>
	| commits instance |
	commits := self
		           commitBase: [
			           self makeMockClassWithMethods: [ :builder |
				           builder
					           slots: #( shared );
					           classSlots: #( registry ) ].
			           (self makeOtherMockClass: [ :builder | builder superclass: self mockClass ])
				           compile: 'added ^ 1' classified: 'accessing';
				           compile: 'shared ^ shared ifNil: [ shared := 3 ]' classified: 'accessing' ]
		           ours: [ self otherMockClass compile: 'added ^ 2' ]
		           theirs: [
			           self otherMockClass removeFromSystem.
			           self mockClass removeFromSystem.
			           self makeMockClassWithMethods: [ :builder |
				           builder
					           beTrait;
					           slots: #( shared );
					           classSlots: #( registry ) ].
			           (self makeOtherMockClass: [ :builder | builder traitComposition: self mockClass ])
				           compile: 'added ^ 1' classified: 'accessing';
				           compile: 'shared ^ shared ifNil: [ shared := 3 ]' classified: 'accessing' ].
	instance := self otherMockClass new.
	instance instVarNamed: 'shared' put: 42.
	self otherMockClass instVarNamed: 'registry' put: 43.

	commits do: [ :imageCommit |
		self assertWorkingCopyIsAt: (self
			 merge: commits second
			 into: commits first
			 imageAt: imageCommit
			 resolvingWith: [ :conflict | self fail ]).
		self assert: self otherMockClass superclass identicalTo: Object.
		self assert: (self otherMockClass includesTrait: self mockClass).
		self assert: self otherMockClass new added equals: 2.
		self assert: self otherMockClass new shared equals: 3.
		self assert: instance shared equals: 42.
		self assert: (self otherMockClass instVarNamed: 'registry') equals: 43 ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeClassReplacedByTraitWithMissingTrait [

	self
		mergeIncoming: [
			self mockClass removeFromSystem.
			self makeOtherMockClass: [ :builder |
				builder
					package: self packageName2;
					beTrait ].
			(self makeMockClass: [ :builder |
				 builder
					 beTrait;
					 traitComposition: self otherMockClass ]) compile: 'added ^ 1' classified: 'accessing' ]
		into: [ self makeMockClassWithMethods: [ :builder |  ] ]
		afterLoading: [ self otherMockClass removeFromSystem ].

	self deny: self mockClass isTrait.
	self assertCollection: self mockClass localSelectors hasSameElements: #( changed unchanged ).
	self assertCollection: self mockClass class localSelectors hasSameElements: #( changed unchanged )
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeClassReplacedByTraitWithoutItsSubclass [

	| commits |
	commits := self
		           commitBase: [
			           self makeMockClassWithMethods: [ :builder |  ].
			           (self makeOtherMockClass: [ :builder | builder superclass: self mockClass ])
				           compile: 'removed ^ 1'
				           classified: 'accessing' ]
		           ours: [ self addFile ]
		           theirs: [
			           self otherMockClass removeFromSystem.
			           self mockClass removeFromSystem.
			           self makeMockClassWithMethods: [ :builder | builder beTrait ] ].

	commits do: [ :imageCommit |
		self assertWorkingCopyIsAt: (self
			 merge: commits second
			 into: commits first
			 imageAt: imageCommit
			 resolvingWith: [ :conflict | self fail ]).
		self assert: self mockClass isTrait.
		self deny: (self class environment includesKey: #IcebergMockOtherClass) ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeClassWithNameOfTraitOfAnotherPackageRefusesItsSubclass [
	"The subclass would inherit from the loaded trait."

	self
		mergeIncoming: [
			self makeMockClassWithMethods: [ :builder |  ].
			(self makeOtherMockClass: [ :builder | builder superclass: self mockClass ]) compile: 'added ^ 1' classified: 'accessing' ]
		into: [ ]
		afterLoading: [
			self makeMockClass: [ :builder |
				builder
					package: self packageName2;
					beTrait ] ].

	self assert: self mockClass isTrait.
	self assertEmpty: self mockClass localSelectors.
	self deny: (self class environment includesKey: #IcebergMockOtherClass)
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testMergeCommitInHistoryShouldDoNothing [

	"If the image corresponds to the head commit and the commit we want to merge is in the history of the head commit, the merge should be ignored.
	
	(c2)  -  HEAD commit / Image reference commit
	 |
	 v
	(c1)  -  merge commit
	
	expected
	
	(c2)  -  HEAD commit / Image reference commit
	 |
	 v
	(c1)
	
	(arrows meaning parent)
	"
	| headCommit mergeCommit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	mergeCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	headCommit := self repository commitWithMessage: 'Change 1'.

	self assert: headCommit equals: self repository workingCopy referenceCommit.
	self assert: headCommit parent equals: mergeCommit.
	self assert: self repository workingCopy isModified not.
	
	self repository workingCopy mergeCommit: mergeCommit.
	
	self assert: self repository headCommit equals: headCommit.
	self assert: headCommit equals: self repository workingCopy referenceCommit.
	self assert: self repository workingCopy isModified not.
]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeFastForwardClassRemovalIsAppliedToWorkingCopy [

	| headCommit mergeCommit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.

	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy removeClassNamed: 'IceGeneratedClassForTesting'.
	mergeCommit := self repository commitWithMessage: 'Removal 1'.

	self repository branch commit: headCommit.
	self repository branch checkout.
	self assertClassExists: 'IceGeneratedClassForTesting'.

	self repository workingCopy mergeCommit: mergeCommit.
	self denyClassExists: 'IceGeneratedClassForTesting'.
]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeFastForwardMethodRemovalIsAppliedToWorkingCopy [

	| headCommit mergeCommit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol;
		createMethod: 'm ^ 42' inClass: 'IceGeneratedClassForTesting'.

	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy removeMethod: #m fromClass:  'IceGeneratedClassForTesting'.
	mergeCommit := self repository commitWithMessage: 'Removal 1'.

	self repository branch commit: headCommit.
	self repository branch checkout.
	self assertClassExists: 'IceGeneratedClassForTesting'.
	self assertMethodExists: #m inClass: 'IceGeneratedClassForTesting'.
	
	self repository workingCopy mergeCommit: mergeCommit.

	self denyMethodExists: #m inClass: 'IceGeneratedClassForTesting'.

]

{ #category : 'tests - merge cases' }
IceMergeTest >> testMergeForgetsThePackageThatItRemoves [

	| mergeCommit |
	self workingCopy addPackageNamed: self packageName1.
	self workingCopy addPackageNamed: self packageName2.
	self repository createBranch: 'change' inCommit: (self repository commitWithMessage: 'First commit').
	(self workingCopy packageNamed: self packageName2) remove.
	mergeCommit := self repository commitWithMessage: 'Remove a package'.
	(self repository branchNamed: 'master') checkout.
	self workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: self packageName1 asSymbol.
	self repository commitWithMessage: 'Change 1'.
	self assert: (self workingCopy includesPackageNamed: self packageName2).

	self workingCopy mergeCommit: mergeCommit.

	self assertCollection: self workingCopy packageNames hasSameElements: { self packageName1 }
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testMergeImageReferenceCommitInHistoryShouldDoNothing [

	"If the image corresponds to the merge commit and is in the history of the head commit, the merge should be ignored.
	
	(c2)  -  HEAD commit
	 |
	 v
	(c1)  -  Image reference commit / merge commit
	
	expected
	
	(c2)  -  HEAD commit
	 |
	 v
	(c1)  -  Image reference commit
	
	(arrows meaning parent)
	"
	| headCommit mergeCommit |
	
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	mergeCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	headCommit := self repository commitWithMessage: 'Change 1'.
	
	mergeCommit checkout.

	self assert: headCommit parent equals: self repository workingCopy referenceCommit.
	self assert: mergeCommit equals: self repository workingCopy referenceCommit.
	self assert: self repository workingCopy isModified not.
	
	self repository workingCopy mergeCommit: mergeCommit.
	
	self assert: headCommit parent equals: self repository workingCopy referenceCommit.
	self assert: mergeCommit equals: self repository workingCopy referenceCommit.
	self assert: self repository workingCopy isModified not.
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testMergeKeepsAnAddedPackage [

	| base mergeCommit |
	self workingCopy addPackageNamed: self packageName1.
	base := self repository commitWithMessage: 'First commit'.
	self repository createBranch: 'change' inCommit: base.
	self workingCopy createClass: 'IceGeneratedClassForTesting' inPackage: self packageName1 asSymbol.
	mergeCommit := self repository commitWithMessage: 'Change 1'.
	(self repository branchNamed: 'master') checkout.
	self workingCopy createClass: 'IceGeneratedClassForTesting2' inPackage: self packageName1 asSymbol.
	self repository commitWithMessage: 'Change 2'.
	self workingCopy addPackageNamed: self packageName2.

	self workingCopy mergeCommit: mergeCommit.

	self assert: self repository headCommit isMergeCommit.
	self assert: self workingCopy packages size equals: 2.
	self assertCollection: self workingCopy packageNames hasSameElements: {
		self packageName1.
		self packageName2 }.
	self assertCollection: (self workingCopy modifiedPackages collect: #name) hasSameElements: { self packageName2 }
]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeNonFastForwardClassRemovalIsAppliedToWorkingCopy [

	| headCommit mergeCommit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.

	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy removeClassNamed: 'IceGeneratedClassForTesting'.
	mergeCommit := self repository commitWithMessage: 'Removal 1'.

	self repository branch commit: headCommit.
	self repository branch checkout.
	self assertClassExists: 'IceGeneratedClassForTesting'.
	
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting2'
		inPackage: self packageName1 asSymbol.

	self repository commitWithMessage: 'Other commit'.

	self repository workingCopy mergeCommit: mergeCommit.

	self assertClassExists: 'IceGeneratedClassForTesting2'.
	self denyClassExists: 'IceGeneratedClassForTesting'.
]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeNonFastForwardLocalMethodAdditionIsNotInMergeTree [

	| headCommit mergeCommit mergeTree |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol;
		createMethod: 'm ^ 42' inClass: 'IceGeneratedClassForTesting'.

	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy removeMethod: #m fromClass:  'IceGeneratedClassForTesting'.
	mergeCommit := self repository commitWithMessage: 'Removal 1'.

	self repository branch commit: headCommit.
	self repository branch checkout.
	self assertClassExists: 'IceGeneratedClassForTesting'.
	self assertMethodExists: #m inClass: 'IceGeneratedClassForTesting'.
	
	self repository workingCopy
		createMethod: 'm2 ^ 43' inClass: 'IceGeneratedClassForTesting'.

	self repository commitWithMessage: 'Other commit'.

	
	mergeTree := IceMerge new
		repository: self repository;
		mergeCommit: mergeCommit;
		mergeTree.

	self deny: ((mergeTree / self packageName1 / 'IceGeneratedClassForTesting')
		includesKey: #m2).


]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeNonFastForwardLocalMethodModificationIsNotInMergeTree [

	| headCommit mergeCommit mergeTree |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol;
		createMethod: 'm ^ 42' inClass: 'IceGeneratedClassForTesting';
		createMethod: 'm2 ^ 43' inClass: 'IceGeneratedClassForTesting'.

	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy removeMethod: #m fromClass:  'IceGeneratedClassForTesting'.
	mergeCommit := self repository commitWithMessage: 'Removal 1'.

	self repository branch commit: headCommit.
	self repository branch checkout.
	self assertClassExists: 'IceGeneratedClassForTesting'.
	self assertMethodExists: #m inClass: 'IceGeneratedClassForTesting'.
	
	self repository workingCopy createMethod: 'm2 ^ 44' inClass: 'IceGeneratedClassForTesting'.

	self repository commitWithMessage: 'Other commit'.

	
	mergeTree := IceMerge new
		repository: self repository;
		mergeCommit: mergeCommit;
		mergeTree.

	self deny: ((mergeTree / self packageName1 / 'IceGeneratedClassForTesting')
		includesKey: #m2).


]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeNonFastForwardLocalMethodRemovalIsNotInMergeTree [

	| headCommit mergeCommit mergeTree |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol;
		createMethod: 'm ^ 42' inClass: 'IceGeneratedClassForTesting';
		createMethod: 'm2 ^ 43' inClass: 'IceGeneratedClassForTesting'.

	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy removeMethod: #m fromClass:  'IceGeneratedClassForTesting'.
	mergeCommit := self repository commitWithMessage: 'Removal 1'.

	self repository branch commit: headCommit.
	self repository branch checkout.
	self assertClassExists: 'IceGeneratedClassForTesting'.
	self assertMethodExists: #m inClass: 'IceGeneratedClassForTesting'.
	
	self repository workingCopy removeMethod: #m2 fromClass:  'IceGeneratedClassForTesting'.

	self repository commitWithMessage: 'Other commit'.

	
	mergeTree := IceMerge new
		repository: self repository;
		mergeCommit: mergeCommit;
		mergeTree.

	self deny: ((mergeTree / self packageName1 / 'IceGeneratedClassForTesting')
		includesKey: #m2).


]

{ #category : 'tests - merge operations' }
IceMergeTest >> testMergeNonFastForwardMethodRemovalIsAppliedToWorkingCopy [

	| headCommit mergeCommit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol;
		createMethod: 'm ^ 42' inClass: 'IceGeneratedClassForTesting'.

	headCommit := self repository commitWithMessage: 'First commit'.

	self repository workingCopy removeMethod: #m fromClass:  'IceGeneratedClassForTesting'.
	mergeCommit := self repository commitWithMessage: 'Removal 1'.

	self repository branch commit: headCommit.
	self repository branch checkout.
	self assertClassExists: 'IceGeneratedClassForTesting'.
	self assertMethodExists: #m inClass: 'IceGeneratedClassForTesting'.
	
	self repository workingCopy
		createMethod: 'm2 ^ 43' inClass: 'IceGeneratedClassForTesting'.

	self repository commitWithMessage: 'Other commit'.

	self repository workingCopy mergeCommit: mergeCommit.

	self assertMethodExists: #m2 inClass: 'IceGeneratedClassForTesting'.
	self denyMethodExists: #m inClass: 'IceGeneratedClassForTesting'.

]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeTraitReplacedByClassKeepsUserOfAnotherPackage [

	self
		mergeIncoming: [
			self mockClass removeFromSystem.
			self makeMockClassWithMethods: [ :builder |  ] ]
		into: [
			self makeMockClassWithMethods: [ :builder |
				builder
					beTrait;
					slots: #( kept ) ] ]
		afterLoading: [
			self makeOtherMockClass: [ :builder |
				builder
					package: self packageName2;
					traitComposition: self mockClass ] ].

	self assert: self mockClass isTrait.
	self assert: (self otherMockClass includesTrait: self mockClass).
	self assertCollection: self otherMockClass slotNames hasSameElements: #( kept ).
	self assertCollection: self otherMockClass selectors hasSameElements: #( changed unchanged )
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeTraitReplacedByClassWithItsUser [

	<ignoreNotImplementedSelectors: #( added )>
	| commits instance |
	commits := self
		           commitBase: [
			           self makeMockClassWithMethods: [ :builder |
				           builder
					           beTrait;
					           slots: #( shared );
					           classSlots: #( registry ) ].
			           (self makeOtherMockClass: [ :builder | builder traitComposition: self mockClass ])
				           compile: 'added ^ 1'
				           classified: 'accessing' ]
		           ours: [ self otherMockClass compile: 'added ^ 2' ]
		           theirs: [
			           self otherMockClass removeFromSystem.
			           self mockClass removeFromSystem.
			           self makeMockClassWithMethods: [ :builder |
				           builder
					           slots: #( shared );
					           classSlots: #( registry ) ].
			           (self makeOtherMockClass: [ :builder | builder superclass: self mockClass ])
				           compile: 'added ^ 1'
				           classified: 'accessing' ].
	instance := self otherMockClass new.
	instance instVarNamed: 'shared' put: 42.
	self otherMockClass instVarNamed: 'registry' put: 43.

	commits do: [ :imageCommit |
		self assertWorkingCopyIsAt: (self
			 merge: commits second
			 into: commits first
			 imageAt: imageCommit
			 resolvingWith: [ :conflict | self fail ]).
		self assert: self otherMockClass superclass identicalTo: self mockClass.
		self assertEmpty: self otherMockClass traits.
		self assert: self otherMockClass new added equals: 2.
		self assert: (instance instVarNamed: 'shared') equals: 42.
		self assert: (self otherMockClass instVarNamed: 'registry') equals: 43 ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeTraitReplacedByClassWithMissingSuperclass [

	self
		mergeIncoming: [
			self mockClass removeFromSystem.
			self makeOtherMockClass: [ :builder | builder package: self packageName2 ].
			(self makeMockClass: [ :builder | builder superclass: self otherMockClass ]) compile: 'added ^ 1' classified: 'accessing' ]
		into: [ self makeMockClassWithMethods: [ :builder | builder beTrait ] ]
		afterLoading: [ self otherMockClass removeFromSystem ].

	self assert: self mockClass isTrait.
	self assertCollection: self mockClass localSelectors hasSameElements: #( changed unchanged ).
	self assertCollection: self mockClass class localSelectors hasSameElements: #( changed unchanged )
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeTraitReplacedByClassWithMissingTrait [
	"The loaded trait stays, with the methods that another package adds to it."

	self
		mergeIncoming: [
			self mockClass removeFromSystem.
			self makeOtherMockClass: [ :builder |
				builder
					package: self packageName2;
					beTrait ].
			self makeMockClassWithMethods: [ :builder | builder traitComposition: self otherMockClass ] ]
		into: [ self makeMockClassWithMethods: [ :builder | builder beTrait ] ]
		afterLoading: [
			self otherMockClass removeFromSystem.
			self mockClass compile: 'extension ^ 1' classified: '*' , self packageName2 ].

	self assert: self mockClass isTrait.
	self assertCollection: self mockClass localSelectors hasSameElements: #( changed extension unchanged ).
	self assertCollection: self mockClass class localSelectors hasSameElements: #( changed unchanged )
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeTraitReplacedByClassWithoutItsUser [

	| commits |
	commits := self
		           commitBase: [
			           self makeMockClassWithMethods: [ :builder | builder beTrait ].
			           (self makeOtherMockClass: [ :builder | builder traitComposition: self mockClass ])
				           compile: 'removed ^ 1'
				           classified: 'accessing' ]
		           ours: [ self addFile ]
		           theirs: [
			           self otherMockClass removeFromSystem.
			           self mockClass removeFromSystem.
			           self makeMockClassWithMethods: [ :builder |  ] ].

	commits do: [ :imageCommit |
		self assertWorkingCopyIsAt: (self
			 merge: commits second
			 into: commits first
			 imageAt: imageCommit
			 resolvingWith: [ :conflict | self fail ]).
		self deny: self mockClass isTrait.
		self deny: (self class environment includesKey: #IcebergMockOtherClass) ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testMergeTraitWithNameOfClassOfAnotherPackage [

	self mergeIncoming: [ self makeMockClassWithMethods: [ :builder | builder beTrait ] ] into: [ ] afterLoading: [
		(self makeMockClass: [ :builder |
			 builder
				 package: self packageName2;
				 slots: #( kept ) ]) compile: 'changed ^ 42' classified: 'accessing' ].

	self deny: self mockClass isTrait.
	self assert: self mockClass package name equals: self packageName2.
	self assert: self mockClass slotNames asArray equals: #( kept ).
	self assert: self mockClass new changed equals: 42.
	self assertCollection: self mockClass localSelectors hasSameElements: #( changed ).
	self assertEmpty: self mockClass class localSelectors
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testMergeUnloadsPackageRemovedByTheirs [

	| commits |
	commits := self
		           commitBase: [ self makeMockClassWithMethods: [ :builder |  ] ]
		           ours: [ self addFile ]
		           theirs: [ self removePackageFiles ].

	self assertPackageIsRemovedIn: (self merge: commits second into: commits first resolvingWith: [ :conflict | self fail ])
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClass [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self makeMockClass: [ :builder | builder slots: #( ours ) ] ]
		theirs: [ self makeMockClass: [ :builder | builder slots: #( theirs ) ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassComment [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self makeMockClass: [ :builder | builder comment: 'Ours' ] ]
		theirs: [ self makeMockClass: [ :builder | builder comment: 'Theirs' ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassKeepsIncomingClassSide [
	"Only the instance side is a conflict: keeping ours must not drop the class side that only they changed."

	| commits merged |
	commits := self
		           commitBase: [ self makeMockClass: [ :builder | ] ]
		           ours: [ self makeMockClass: [ :builder | builder slots: #( ours ) ] ]
		           theirs: [ self makeMockClass: [ :builder | builder slots: #( theirs ); classSlots: #( theirClassSide ) ] ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict | conflict selectRight ].

	self assertWorkingCopyIsAt: merged.
	self assert: self mockClass slotNames asArray equals: #( ours ).
	self assert: self mockClass class slotNames asArray equals: #( theirClassSide )
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassRemovedByOurs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self mockClass removeFromSystem ]
		theirs: [ self makeMockClass: [ :builder | builder slots: #( theirs ) ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassRemovedByTheirs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self makeMockClass: [ :builder | builder slots: #( ours ) ] ]
		theirs: [ self mockClass removeFromSystem ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassReplacedByTrait [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self makeMockClass: [ :builder | builder slots: #( ours ) ] ]
		theirs: [
			self mockClass removeFromSystem.
			self makeMockClassWithMethods: [ :builder | builder beTrait; slots: #( theirs ) ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassSide [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self makeMockClass: [ :builder | builder classSlots: #( ours ) ] ]
		theirs: [ self makeMockClass: [ :builder | builder classSlots: #( theirs ) ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassSideMethodOfClassRemovedByOurs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self mockClass removeFromSystem ]
		theirs: [ self mockClass class compile: 'changed ^ 3' ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInClassSideMethodOfClassRemovedByTheirs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self mockClass class compile: 'changed ^ 2' ]
		theirs: [ self mockClass removeFromSystem ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInExtensionFileRemovedByOurs [

	self
		assertMergeOf: [
			self makeMockClass: [ :builder |  ].
			self makeExtensionMethods ]
		ours: [ self removeExtensionMethods ]
		theirs: [ self otherMockClass compile: 'changed ^ 3' ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInExtensionFileRemovedByTheirs [

	self
		assertMergeOf: [
			self makeMockClass: [ :builder |  ].
			self makeExtensionMethods ]
		ours: [ self otherMockClass compile: 'changed ^ 2' ]
		theirs: [ self removeExtensionMethods ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInExtensionsKeepsRemovalOfOtherSide [
	"Each version removed the methods of one side, so only the instance side is a conflict. Keeping their instance side must not bring back the class side that they removed."

	| commits merged |
	commits := self
		           commitBase: [
			           self makeMockClass: [ :builder |  ].
			           self makeExtensionMethods ]
		           ours: [ self removeExtensionMethodsOf: self otherMockClass ]
		           theirs: [
			           self otherMockClass compile: 'changed ^ 3'.
			           self removeExtensionMethodsOf: self otherMockClass class ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict | conflict selectLeft ].

	self assertWorkingCopyIsAt: merged.
	self assertCollection: self otherMockClass localSelectors hasSameElements: #( changed unchanged ).
	self assertEmpty: self otherMockClass class localSelectors
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInExtensionsRemovedByOurs [

	self
		assertMergeOf: [
			self makeMockClass: [ :builder |  ].
			self makeExtensionMethods ]
		ours: [ self removeExtensionMethodsOf: self otherMockClass ]
		theirs: [ self otherMockClass compile: 'changed ^ 3' ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInExtensionsRemovedByTheirs [

	self
		assertMergeOf: [
			self makeMockClass: [ :builder |  ].
			self makeExtensionMethods ]
		ours: [ self otherMockClass compile: 'changed ^ 2' ]
		theirs: [ self removeExtensionMethodsOf: self otherMockClass ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInMethod [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self mockClass compile: 'changed ^ 2' ]
		theirs: [ self mockClass compile: 'changed ^ 3' ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInMethodKeepsOurClassSide [

	| commits merged |
	commits := self
		           commitBase: [ self makeMockClassWithMethods: [ :builder | ] ]
		           ours: [ (self makeMockClass: [ :builder | builder classSlots: #( ourClassSide ) ]) compile: 'changed ^ 2' ]
		           theirs: [ self mockClass compile: 'changed ^ 3' ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict | conflict selectLeft ].

	self assertWorkingCopyIsAt: merged.
	self assert: (self mockClass >> #changed) sourceCode equals: 'changed ^ 3'.
	self assert: self mockClass class slotNames asArray equals: #( ourClassSide )
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInMethodRemovedByOurs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self mockClass removeSelector: #changed ]
		theirs: [ self mockClass compile: 'changed ^ 3' ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInMethodRemovedByTheirs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | ] ]
		ours: [ self mockClass compile: 'changed ^ 2' ]
		theirs: [ self mockClass removeSelector: #changed ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInPackageOfExtensionsRemovedByTheirs [

	self
		assertMergeOf: [ self makeExtensionMethods ]
		packageRemovedByTheirsAndChangedBy: [ self otherMockClass compile: 'changed ^ 2' ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInPackageRemovedByTheirs [

	self
		assertMergeOf: [
			self makeMockClassWithMethods: [ :builder |  ].
			self makeOtherMockClass: [ :builder |  ] ]
		packageRemovedByTheirsAndChangedBy: [ self mockClass compile: 'changed ^ 2' ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInTrait [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | builder beTrait ] ]
		ours: [ self makeMockClass: [ :builder | builder beTrait; slots: #( ours ) ] ]
		theirs: [ self makeMockClass: [ :builder | builder beTrait; slots: #( theirs ) ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInTraitRemovedByOurs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | builder beTrait ] ]
		ours: [ self mockClass removeFromSystem ]
		theirs: [ self makeMockClass: [ :builder | builder beTrait; slots: #( theirs ) ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInTraitRemovedByTheirs [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | builder beTrait ] ]
		ours: [ self makeMockClass: [ :builder | builder beTrait; slots: #( ours ) ] ]
		theirs: [ self mockClass removeFromSystem ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictInTraitReplacedByClass [

	self
		assertMergeOf: [ self makeMockClassWithMethods: [ :builder | builder beTrait ] ]
		ours: [ self makeMockClass: [ :builder | builder beTrait; slots: #( ours ) ] ]
		theirs: [
			self mockClass removeFromSystem.
			self makeMockClassWithMethods: [ :builder | builder slots: #( theirs ) ] ]
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictWithOurClassAfterLoadingRemovalOfItsMethod [
	"The incoming version removed the whole class. The merge window can load the removal of one method, which is no conflict since our version did not change it."

	| commits merged |
	commits := self
		           commitBase: [ self makeMockClassWithMethods: [ :builder | ] ]
		           ours: [ self mockClass compile: 'changed ^ 2' ]
		           theirs: [ self mockClass removeFromSystem ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict |
		          (self mockClass includesSelector: #unchanged) ifTrue: [ self mockClass removeSelector: #unchanged ].
		          conflict selectRight ].

	self assertWorkingCopyIsAt: merged.
	self assert: (self mockClass includesSelector: #unchanged)
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictWithOurVersionAfterLoadingIncomingOne [
	"The merge window can load a version in the image before the user chooses one."

	| commits merged |
	commits := self
		           commitBase: [ self makeMockClassWithMethods: [ :builder | ] ]
		           ours: [ self mockClass removeSelector: #changed ]
		           theirs: [ self mockClass compile: 'changed ^ 3' ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict |
		          self workingCopy loadChangesInWorkingCopy: (IceNode value: conflict leftOperation).
		          self assert: (self mockClass includesSelector: #changed).
		          conflict selectRight ].

	self assertWorkingCopyIsAt: merged.
	self deny: (self mockClass includesSelector: #changed)
]

{ #category : 'tests - merge resolution' }
IceMergeTest >> testResolveConflictsOfClassWithOneVersionForEachSide [
	"A class and its class side are two conflicts, but one definition for Monticello."

	| commits merged |
	commits := self
		           commitBase: [ self makeMockClass: [ :builder | ] ]
		           ours: [ self makeMockClass: [ :builder | builder slots: #( ours ); classSlots: #( ourClassSide ) ] ]
		           theirs: [ self makeMockClass: [ :builder | builder slots: #( theirs ); classSlots: #( theirClassSide ) ] ].

	merged := self merge: commits second into: commits first resolvingWith: [ :conflict |
		          conflict definition isMeta
			          ifTrue: [ conflict selectRight ]
			          ifFalse: [ conflict selectLeft ] ].

	self assertWorkingCopyIsAt: merged.
	self assert: self mockClass slotNames asArray equals: #( theirs ).
	self assert: self mockClass class slotNames asArray equals: #( ourClassSide )
]

{ #category : 'tests - merge cases' }
IceMergeTest >> testTrimergeShouldRaiseError [
	"If the image, HEAD and merge commit are three different commits, we should avoid merging.
	
	(c3)  -  HEAD commit
	 |
	 v
	(c2)  -  merge commit
	 |
	 v
	(c1)  -  Image reference commit
	
	expected
	
	 * IceMergeAborted
	
	(arrows meaning parent)
	"

	| referenceCommit headCommit mergeCommit |
	self repository workingCopy addPackageNamed: self packageName1.
	self repository workingCopy addPackageNamed: self packageName2.
	referenceCommit := self repository commitWithMessage: 'First commit'.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting'
		inPackage: self packageName1 asSymbol.
	mergeCommit := self repository commitWithMessage: 'Change 1'.
	self repository workingCopy
		createClass: 'IceGeneratedClassForTesting2'
		inPackage: self packageName1 asSymbol.
	headCommit := self repository commitWithMessage: 'Change 2'.
	referenceCommit adopt.
	self assert: headCommit parent equals: mergeCommit.
	self assert: mergeCommit parent equals: self repository workingCopy referenceCommit.
	self
		should: [ "Experimental issue. If we merge and we have dirty package we should just resume"
			[ self repository workingCopy mergeCommit: mergeCommit ]
				on: Warning
				do: #resume ]
		raise: IceMergeAborted.
	self assert: headCommit parent equals: mergeCommit.
	self assert: mergeCommit parent equals: self repository workingCopy referenceCommit
]
