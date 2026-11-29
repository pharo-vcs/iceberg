"
Adapter for allowing metacello to use Iceberg to download packages and versions.
"
Class {
	#name : 'IceMetacelloRepositoryAdapter',
	#superclass : 'Object',
	#instVars : [
		'repository',
		'projectVersion',
		'type'
	],
	#category : 'Iceberg-Adapters',
	#package : 'Iceberg',
	#tag : 'Adapters'
}

{ #category : 'instance creation' }
IceMetacelloRepositoryAdapter class >> for: anIceRepository withVersion: aString [ 

	| projectVersion |
		
	projectVersion := aString isEmptyOrNil 
		ifTrue: [ anIceRepository head description ]
		ifFalse: [ aString ].

	^ self new 
		repository: anIceRepository;
		projectVersion: projectVersion;
		yourself
]

{ #category : 'comparing' }
IceMetacelloRepositoryAdapter >> = other [
	^ other species = self species 
		and: [ other description = self description ]
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> addTo: aMCRepositoryGroup [ 
	"Do nothing, we do not need to register the repository into the monticello registry"
]

{ #category : 'metacello' }
IceMetacelloRepositoryAdapter >> baselineOf: aProjectName [
	"The baseline as my description says: at the ref it names, or as the clone is when it names none"
	^ self baselineOf: aProjectName atVersion: projectVersion
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> baselineOf: aProjectName atVersion: aRefName [
	"The Monticello definitions of BaselineOf<aProjectName> at aRefName (a tag, a branch, a commit; see commitAt:), read from its commit: nothing is checked out or loaded. nil when that commit has no such package"

	| commit name |
	commit := self commitAt: aRefName.
	name := 'BaselineOf' , aProjectName.
	(commit includesPackageNamed: name) ifFalse: [ ^ nil ].
	^ (self repository mcVersionFor:
		   (IceSavedPackageVersion fromCommit: commit package: (IcePackage named: name repository: self repository) mcPackage)) snapshot
		  definitions
]

{ #category : 'testing' }
IceMetacelloRepositoryAdapter >> canUpgradeTo: anMCGitBasedRepository [ 
  (anMCGitBasedRepository isKindOf: self class) ifFalse: [ ^ false ].

  ^ self projectPath = anMCGitBasedRepository projectPath 
	and: [ self repoPath = anMCGitBasedRepository repoPath and: [ self projectVersion = anMCGitBasedRepository projectVersion ]]
]

{ #category : 'private' }
IceMetacelloRepositoryAdapter >> checkOutProjectVersion [
	"Metacello reads my packages from the working copy, so the clone must be at the commit my description names. A clone already at that commit is left as it is, on its branch if it is on one. Checking out over uncommitted changes would discard them: that is refused"

	| commitish |
	commitish := self repository commitishNamed: projectVersion.
	commitish commit = self repository headCommit ifTrue: [ ^ self ].
	self repository hasUncommittedFileChanges ifTrue: [
		IceCheckoutConflictError signal: ('{1} has uncommitted changes in {2}, which checking out {3} would discard' format: {
			 self repository name.
			 self repository location fullName.
			 projectVersion }) ].
	commitish checkoutWithStrategy: IceCheckoutDoNotLoadPackages new
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> commitAt: aRefName [
	"The commit aRefName names: a tag (v1.0.0), a local branch, a branch of the origin remote (master in a fresh clone), or a commit (3f2a91c). Signals NotFound when it names none"

	| notFound |
	self repository tags detect: [ :each | each name = aRefName ] ifFound: [ :tag | ^ tag commit ].
	notFound := [ NotFound signalFor: aRefName in: self repository ].
	^ self repository lookupCommit: aRefName ifAbsent: [
			  self repository remotes ifEmpty: [ ^ notFound value ].
			  self repository lookupCommit: self repository origin name , '/' , aRefName ifAbsent: notFound ]
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> description [
		
	^ self repository origin url, '[', projectVersion, ']'
]

{ #category : 'fetching' }
IceMetacelloRepositoryAdapter >> fetchPackageNamed: aString [
	"The fetch operation just makes sure we have the correct version in disk"

	self checkOutProjectVersion
]

{ #category : 'fetching' }
IceMetacelloRepositoryAdapter >> fetchUnlessItHas: aRefName [
	"Fetch from my repository's remotes unless it already has the commit aRefName names (see commitAt:)"

	[ self commitAt: aRefName ]
		on: NotFound
		do: [ self repository remotes ifNotEmpty: [ self repository fetch ] ]
]

{ #category : 'metacello' }
IceMetacelloRepositoryAdapter >> fileFormat [
	"The format my packages are written in at the ref my description names"

	^ self fileFormatAt: projectVersion
]

{ #category : 'metacello' }
IceMetacelloRepositoryAdapter >> fileFormatAt: aRefName [
	"The format my packages are written in at aRefName (see commitAt:), as its .properties names it: #tonel or #filetree"

	^ (self commitAt: aRefName) properties fileFormat id
]

{ #category : 'initialization' }
IceMetacelloRepositoryAdapter >> flushForScriptGet [
	"Metacello's get loads a fresh copy of the baseline: fetch what the remotes got since the clone was made or last fetched"

	self repository remotes ifNotEmpty: [ self repository fetch ]
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> getOrCreateIcebergRepository [

	^ self repository
]

{ #category : 'testing' }
IceMetacelloRepositoryAdapter >> hasNoLoadConflicts: anMCGitBasedRepository [
	"Copied from MCGitBasedNetworkRepository"
  	(anMCGitBasedRepository isKindOf: self class) ifFalse: [ ^ false ].

	^ self projectPath = anMCGitBasedRepository projectPath and: [
		self repoPath = anMCGitBasedRepository repoPath and: [ 
			self projectVersion = anMCGitBasedRepository projectVersion ] ]
]

{ #category : 'comparing' }
IceMetacelloRepositoryAdapter >> hash [
	"Not a good hash, but is copied from MCRepository"
	^ self description hash
]

{ #category : 'compatibility' }
IceMetacelloRepositoryAdapter >> isRemote [
	"User for Komitter"
	^ false
]

{ #category : 'testing' }
IceMetacelloRepositoryAdapter >> isValid [
	^ true
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> loadPackageNamed: aName intoLoader: aLoader [

	| package found |

	"We need to check if we have the correct version of the package"
	self fetchPackageNamed: aName.

	package := self repository workingCopy packageNamed: aName.
	found := package latestVersion mcVersion.
	aLoader addVersion: found.
	^ {
		  found.
		  self }
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> packageNamed: aName [

	^ self packageNamed: aName ifAbsent: [ NotFound signal: aName ]
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> packageNamed: aName ifAbsent: aBlock [

	^ self
		packageNamed: aName
		ifPresent: [ :found | found ]
		ifAbsent: aBlock
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> packageNamed: aName ifPresent: aBlock [

	^ self
		  packageNamed: aName
		  ifPresent: aBlock
		  ifAbsent: [ NotFound signal: aName ]
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> packageNamed: aName ifPresent: presentBlock ifAbsent: absentBlock [

	| package |
	self checkOutProjectVersion.

	package := self repository workingCopy
		           packageNamed: aName
		           ifAbsent: [ ^ absentBlock value ].
	^ presentBlock value: package latestVersion mcVersion
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> projectPath [
	^ self repository origin projectPath
]

{ #category : 'metacello' }
IceMetacelloRepositoryAdapter >> projectUrl [
	"Where my project lives for Metacello, without the version my description names"

	^ type projectUrl
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> projectVersion [
	^ projectVersion
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> projectVersion: anObject [
	projectVersion := anObject
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> repoPath [
	^ self repository subdirectory 
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> repository [

	^ repository
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> repository: anObject [
	repository := anObject
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> repositoryDescription [
	^ self repository description

]

{ #category : 'querying' }
IceMetacelloRepositoryAdapter >> repositoryVersionString [
	^ self repository workingCopy referenceCommit id
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> type: anIceMetacelloRepositoryType [
	"The repository type that made me, which holds my description"

	type := anIceMetacelloRepositoryType
]

{ #category : 'compatibility' }
IceMetacelloRepositoryAdapter >> unregister [

	^ MCRepositoryGroup default removeRepository: self
]

{ #category : 'versions' }
IceMetacelloRepositoryAdapter >> versionFrom: aVersionName [ 
	| packageName package version |
	packageName := (MCFileTreeRepository parseName: aVersionName) first.
	package := self repository packageNamed: packageName.
	
	version := package latestVersion.
	version info name = aVersionName ifFalse: [
		version := package versions detect: [ :ver | ver info name = aVersionName ]].
	
	^ version mcVersion
	
	
	
	
]

{ #category : 'accessing' }
IceMetacelloRepositoryAdapter >> versions [
	"The versions of the project: my repository's tags, each answering name and date"

	^ self repository tags
]
