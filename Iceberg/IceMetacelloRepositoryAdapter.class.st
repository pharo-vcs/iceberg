"
Adapter for allowing metacello to use Iceberg to download packages and versions.
"
Class {
	#name : 'IceMetacelloRepositoryAdapter',
	#superclass : 'Object',
	#instVars : [
		'repository',
		'projectVersion'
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
IceMetacelloRepositoryAdapter >> description [
		
	^ self repository origin url, '[', projectVersion, ']'
]

{ #category : 'fetching' }
IceMetacelloRepositoryAdapter >> fetchPackageNamed: aString [
	"The fetch operation just makes sure we have the correct version in disk"

	self checkOutProjectVersion
]

{ #category : 'initialization' }
IceMetacelloRepositoryAdapter >> flushForScriptGet [
	"do nothing"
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
