"
I am a repository kept in memory with Monticello repositories instead of git, so tests of Iceberg can run without git and without disk.

## Variables

### Instance variables

- **branchRepository** (`MCRepository`): the versions of the branches.
- **codeRepository** (`MCRepository`): the versions of the code.
- **head** (`IceCommitish`): the current branch or commit.
- **remotes** (`Dictionary` of `IceMemoryRemote`): the remotes, by name.
- **remoteBranchRepository** (`MCRepository`): the versions of the remote branches.
- **tagDictionary** (`Dictionary`): the tags, by name.
"
Class {
	#name : 'IceMemoryRepository',
	#superclass : 'IceRepository',
	#instVars : [
		'branchRepository',
		'codeRepository',
		'head',
		'remotes',
		'remoteBranchRepository',
		'tagDictionary'
	],
	#category : 'Iceberg-Memory-Core',
	#package : 'Iceberg-Memory',
	#tag : 'Core'
}

{ #category : 'examples' }
IceMemoryRepository class >> exampleDetachedHead [

	| repository |
	repository := self exampleWithNoChanges.
	repository head commit checkout.
	self assert: repository head isDetached.
	^ repository
]

{ #category : 'examples' }
IceMemoryRepository class >> exampleDetachedWorkingCopy [

	| repository |
	repository := self exampleNotLoaded.
	repository workingCopy addPackageNamed: 'AnotherNonExistentPackage'.
	repository commitWithMessage: 'a second commit'.
	repository head commit ancestors anyOne checkout.
	self assert: repository workingCopy isDetached.
	^ repository
]

{ #category : 'examples' }
IceMemoryRepository class >> exampleNotLoaded [

	| repository |
	repository := self exampleUnbornRepository.
	repository workingCopy addPackageNamed: 'NewPackageInMemory'.
	repository commitWithMessage: 'first commit'.
	repository unload.
	self assert: repository workingCopy isLoaded not.
	^ repository
]

{ #category : 'examples' }
IceMemoryRepository class >> exampleUnbornRepository [

	| repository |
	repository := IceMemoryRepository new.
	self assert: repository branch isUnbornBranch.
	^ repository
]

{ #category : 'examples' }
IceMemoryRepository class >> exampleWithChanges [

	| repository anotherPackageName |
	anotherPackageName := 'AnotherNonExistentPackage' asSymbol.
	repository := self exampleWithNoChanges.
	repository workingCopy addPackageNamed: anotherPackageName.
	(Object << 'IceGeneratedClassForUI' package: anotherPackageName) install.
	self assert: repository isModified.
	^ repository
]

{ #category : 'examples' }
IceMemoryRepository class >> exampleWithNoChanges [

	| repository |
	repository := self exampleNotLoaded.
	repository checkout.
	self assert: repository isModified not.
	^ repository
]

{ #category : 'instance creation' }
IceMemoryRepository class >> new [

	| newRepository |
	newRepository := super new.
	newRepository
		initializeWithBranchRepository: MCDictionaryRepository new
		initializeWithCodeRepository: MCDictionaryRepository new.
	^ newRepository
]

{ #category : 'API - branches' }
IceMemoryRepository >> allBranches [
	
	^ self latestMCCommits collect: [ :latestVersion |
			(IceMemoryLocalBranch new
				name: latestVersion package name;
				repository: self;
				commit: (IceMemoryCommit new
					repository: self;
					mcCommit: latestVersion;
					yourself);
				yourself)						
			yourself ]
]

{ #category : 'API - accessing' }
IceMemoryRepository >> branch [
	
	head validateIsBranch.
	^ head
]

{ #category : 'API - branches' }
IceMemoryRepository >> branchNamed: aName ifPresent: presentBlock ifAbsent: absentBlock [
	
	^ self
		latestMCVersionForBranchNamed: aName
		ifPresent:  [ :latestVersion | 
			^ IceMemoryLocalBranch new
				name: latestVersion package name;
				repository: self;
				commit: (IceMemoryCommit new
					repository: self;
					mcCommit: latestVersion;
					yourself);
				yourself ]
		ifAbsent: absentBlock
		inBranchMCRepository: branchRepository
]

{ #category : 'private - accessing' }
IceMemoryRepository >> branchRepository [
	^ branchRepository
]

{ #category : 'API - registry' }
IceMemoryRepository >> checkForRegistryConflicts [

	"Nothing. I never create registry conflicts"
]

{ #category : 'private - accessing' }
IceMemoryRepository >> codeRepository [
	^ codeRepository
]

{ #category : 'private - commits' }
IceMemoryRepository >> commitPackage: aMCPackage author: aString ancestors: ancestors dependencies: dependencies inInternalRepository: aRepository [ 
	
	^ self
		commitPackage: aMCPackage
		author: aString
		message: ''
		ancestors: ancestors
		dependencies: dependencies
		inInternalRepository: aRepository
]

{ #category : 'private - commits' }
IceMemoryRepository >> commitPackage: aMCPackage author: authorString message: messageString ancestors: ancestors dependencies: dependencies inInternalRepository: aRepository [

	| newCommit timeStamp |
	timeStamp := self timeStampAfter: ancestors.
	newCommit := MCVersion new
		             setPackage: aMCPackage
		             info: (MCVersionInfo
			              name: aMCPackage name
			              id: UUID new
			              message: messageString
			              date: timeStamp asDate
			              time: timeStamp asTime
			              ancestors: ancestors)
		             snapshot: aMCPackage snapshot
		             dependencies: dependencies.
	aRepository storeVersion: newCommit.
	^ newCommit
]

{ #category : 'private - monticello' }
IceMemoryRepository >> computeLoadedVersionOf: anIceSavedPackage [ 
	^ IceSavedPackageVersion
		fromCommit: head commit
		package: anIceSavedPackage
]

{ #category : 'API - branches' }
IceMemoryRepository >> createBranch: branchName inCommit: aCommit [

	| newBranchCommit iceCommit commit |

	(self head isUnbornBranch and: [ aCommit isNoCommit ])
		ifTrue: [ ^ head := IceMemoryUnbornBranch inRepository: self named: branchName ].

	(self hasBranchNamed: branchName)
		ifTrue: [ IceBranchAlreadyExistsError new
			branchName: branchName;
			signal ].

	commit := aCommit isUnknownCommit
		ifTrue: [ self resolveCommit: aCommit ]
		ifFalse: [ aCommit ].

	newBranchCommit := self
		commitPackage: (MCPackage named: branchName)
		author: 'Branch created'
		message: branchName
		ancestors: #()
		dependencies: commit mcCommit dependencies
		inInternalRepository: branchRepository.
		
	"We create an ice commit. This is the commit that is visible in the model"
	iceCommit := IceMemoryCommit new.
	iceCommit repository: self.
	iceCommit mcCommit: newBranchCommit.
	
	^ (self newBranchNamed: branchName commit: iceCommit)
		switch;
		yourself
]

{ #category : 'testing' }
IceMemoryRepository >> hasBranchNamed: aString [ 
	
	"This could be optimized at the cost of complicating a bit the code.
	It is not worth it yet."
	
	[ self branchNamed: aString. ^ true ] on: IceBranchNotFound do: [ ^ false ]
]

{ #category : 'API - tags' }
IceMemoryRepository >> hasTagNamed: aString [ 
	
	^ tagDictionary includesKey: aString
]

{ #category : 'API - accessing' }
IceMemoryRepository >> head [

	^ head
]

{ #category : 'initialization' }
IceMemoryRepository >> initialize [

	super initialize.
	tagDictionary := Dictionary new.
	remotes := Dictionary new
]

{ #category : 'private - initialization' }
IceMemoryRepository >> initializeWithBranchRepository: aRepository initializeWithCodeRepository: anotherRepository [

	branchRepository := aRepository.
	codeRepository := anotherRepository.
	self setHead: (IceMemoryUnbornBranch inRepository: self named: 'master').
]

{ #category : 'private - commits' }
IceMemoryRepository >> internalStoreVersion: aMCVersion [ 
	
	codeRepository storeVersion: aMCVersion
]

{ #category : 'testing' }
IceMemoryRepository >> isPackageExported: anIceSavedPackage [ 
	
	^ head commit packageNames includes: anIceSavedPackage packageName
]

{ #category : 'private - commits' }
IceMemoryRepository >> latestCommitsOf: aRepository [ 

	^ (aRepository sortedVersionInfos
		groupedBy:[ :each | each name ])
			values collect: [ :versions | | versionInfo |
				versionInfo := (versions sorted: [ :a :b | a timeStamp > b timeStamp ]) first.
				aRepository versionWithInfo: versionInfo ]
]

{ #category : 'private - commits' }
IceMemoryRepository >> latestMCCommits [
	
	^ (branchRepository sortedVersionInfos
		groupedBy:[ :each | each name ])
			values collect: [ :versions | | versionInfo |
				versionInfo := (versions sorted: [ :a :b | a timeStamp > b timeStamp ]) first.
				branchRepository versionWithInfo: versionInfo ]
]

{ #category : 'branches' }
IceMemoryRepository >> latestMCVersionForBranchNamed: aName ifPresent: presentBlock ifAbsent: absentBlock inBranchMCRepository: aBranchMCRepository [
	
	| latestVersionInfo latestVersion branchCommits |
	branchCommits := aBranchMCRepository sortedVersionInfos
		select: [ :each | each name = aName ].
	
	branchCommits ifEmpty: [ ^ absentBlock value ].
	
	latestVersionInfo := (branchCommits sorted: [ :a :b | a timeStamp > b timeStamp ]) first.
	latestVersion := aBranchMCRepository versionWithInfo: latestVersionInfo.

	presentBlock value: latestVersion
]

{ #category : 'API - branches' }
IceMemoryRepository >> localBranches [
	
	^ (self latestCommitsOf: branchRepository) collect: [ :latestVersion |
			(IceMemoryLocalBranch new
				name: latestVersion package name;
				repository: self;
				commit: (IceMemoryCommit new
					repository: self;
					mcCommit: latestVersion;
					yourself);
				yourself)						
			yourself ]
]

{ #category : 'API - history' }
IceMemoryRepository >> lookupCommit: commitId ifAbsent: aBlock [

	^ branchRepository allVersionInfos
		  detect: [ :each | each id asString = commitId ]
		  ifFound: [ :info |
			  IceMemoryCommit new
				  repository: self;
				  mcCommit: (branchRepository versionWithInfo: info);
				  yourself ]
		  ifNone: aBlock
]

{ #category : 'private - monticello' }
IceMemoryRepository >> mcVersionFor: iceVersion [

	| branchCommit dependencyCommitInfo |
	"The ice version knows the branch version.
	We lookup the branch commit that knows the specific package versions.
	We then ask the branch commit for the package version for the corresponding version"
	branchCommit := branchRepository versionWithInfo: (MCVersionInfo new
		instVarNamed: 'id'
		put: (UUID fromString: iceVersion commit id asString);
		yourself).
	dependencyCommitInfo := branchCommit dependencies detect: [ :each |
		each package name = iceVersion packageName ].
	^ codeRepository versionWithInfo: dependencyCommitInfo
]

{ #category : 'branches' }
IceMemoryRepository >> newBranchNamed: aString commit: aCommit [

	^ IceMemoryLocalBranch new
		name: aString;
		commit: aCommit;
		repository: self;
		yourself
]

{ #category : 'API - history' }
IceMemoryRepository >> newCommitWalk [
	
	^ IceMemoryCommitWalk forRepository: self
]

{ #category : 'private - changes' }
IceMemoryRepository >> newIndex [
	
	^ IceMemoryIndex on: self
]

{ #category : 'API - commits' }
IceMemoryRepository >> newNoCommit [
	
	^ IceMemoryNoCommit repository: self
]

{ #category : 'API - project' }
IceMemoryRepository >> newProjectFromCommit: aCommit [ 
	
	^ IceMemoryProject onRepository: self
]

{ #category : 'API - project' }
IceMemoryRepository >> newUnbornProject [
	
	^ IceMemoryProject onRepository: self commitish: workingCopy referenceCommit
]

{ #category : 'API - remotes' }
IceMemoryRepository >> origin [
	
	^ self remoteNamed: 'origin'
]

{ #category : 'private - tags' }
IceMemoryRepository >> peelTag: anIceTag [ 
	
	^ tagDictionary at: anIceTag name
]

{ #category : 'printing' }
IceMemoryRepository >> printOn: aStream [
	aStream
		nextPutAll: 'an';
		nextPutAll: self class name
]

{ #category : 'private - remotes' }
IceMemoryRepository >> remoteAt: aString put: aRemote [

	remotes at: aString put: aRemote
]

{ #category : 'API - branches' }
IceMemoryRepository >> remoteBranchNamed: aName ifPresent: presentBlock ifAbsent: absentBlock [ 

	^ self
		latestMCVersionForBranchNamed: aName
		ifPresent: [ :latestVersion | 
			^ IceMemoryRemoteBranch new
				name: latestVersion package name;
				repository: self;
				commit: (IceMemoryCommit new
					repository: self;
					mcCommit: latestVersion;
					yourself);
				yourself ]
		ifAbsent: absentBlock
		inBranchMCRepository: remoteBranchRepository
]

{ #category : 'private - accessing' }
IceMemoryRepository >> remoteBranchRepository [

	^ remoteBranchRepository
]

{ #category : 'initialization' }
IceMemoryRepository >> remoteBranchRepository: aMCRepository [

	remoteBranchRepository := aMCRepository
]

{ #category : 'API - remotes' }
IceMemoryRepository >> remoteNamed: aString ifAbsent: aBlockClosure [ 
	
	^ remotes at: aString ifAbsent: aBlockClosure
]

{ #category : 'API - branches' }
IceMemoryRepository >> remoteTrackedBranches [

	^ remotes flatCollect: [ :each | each branches ]
]

{ #category : 'API - remotes' }
IceMemoryRepository >> remotes [
	
	^ remotes values
]

{ #category : 'API - tags' }
IceMemoryRepository >> removeTag: aTag [
	
	tagDictionary removeKey: aTag name
]

{ #category : 'API - accessing' }
IceMemoryRepository >> setHead: aCommitish [

	head := aCommitish
]

{ #category : 'accessing' }
IceMemoryRepository >> subdirectory [
	"Required for compatibility with some diff utilities that expect a tree"
	^ ''
]

{ #category : 'API - accessing' }
IceMemoryRepository >> subdirectoryPath [
	
	^ RelativePath new
]

{ #category : 'branches' }
IceMemoryRepository >> switchToBranchNamed: aString onCommit: aCommit [ 
	
	head := self newBranchNamed: aString commit: aCommit
]

{ #category : 'API - tags' }
IceMemoryRepository >> tags [
	
	^ tagDictionary keys collect: [ :k | IceTag named: k inRepository: self ]
]

{ #category : 'private - tags' }
IceMemoryRepository >> tagsAt: aString put: anIceMemoryCommit [ 
	
	tagDictionary at: aString put: anIceMemoryCommit
]

{ #category : 'private - commits' }
IceMemoryRepository >> timeStampAfter: ancestors [
	"Branch heads are the versions with the latest timestamp, so a commit must be newer than its ancestors even when the clock did not move since they were created."

	^ ancestors inject: DateAndTime now into: [ :latest :ancestor | latest max: ancestor timeStamp + (Duration nanoSeconds: 1000) ]
]
