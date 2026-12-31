"
I am an iceberg repository that uses libgit as backend.
I have a handle to a LGitRepository that is lazily initialized on usage, and cleaned up on every shutdown (automatically done by uFFI).

Every access to the libgit repository should be wrapped with a call to #handleLibgitError: to manage possible libgit errors and transform them to a correct iceberg error.
"
Class {
	#name : 'IceLibgitRepository',
	#superclass : 'IceRepository',
	#instVars : [
		'location',
		'commitCache',
		'handle'
	],
	#classVars : [
		'DefaultCodeSubdirectory',
		'DefaultFileFormatType',
		'ShareRepositoriesBetweenImages',
		'SharedRepositoriesLocation'
	],
	#category : 'Iceberg-Libgit-Core',
	#package : 'Iceberg-Libgit',
	#tag : 'Core'
}

{ #category : 'settings' }
IceLibgitRepository class >> defaultCodeSubdirectory [
	^ DefaultCodeSubdirectory ifNil: [ DefaultCodeSubdirectory := 'src' ]

]

{ #category : 'settings' }
IceLibgitRepository class >> defaultCodeSubdirectory: aString [
	DefaultCodeSubdirectory := aString

]

{ #category : 'accessing' }
IceLibgitRepository class >> defaultFileFormat [
	^ Smalltalk at: self defaultFileFormatType asSymbol
]

{ #category : 'settings' }
IceLibgitRepository class >> defaultFileFormatType [
	^ DefaultFileFormatType ifNil: [ 
		DefaultFileFormatType := TIceRepositoryWriter traitUsers 
			detect: #isDefault
			ifFound: #name
			ifNone: [ nil "To be filled later (on first demand)" ] ]
]

{ #category : 'settings' }
IceLibgitRepository class >> defaultFileFormatType: anObject [
	DefaultFileFormatType := anObject
]

{ #category : 'settings' }
IceLibgitRepository class >> formatTypeDomainValues [
	^ TIceRepositoryWriter traitUsers 
		ifNotEmpty: [ :users | users collect: [ :each | each description -> each name ] ]
		ifEmpty: [ { 'Undefined' -> nil } ]
]

{ #category : 'rules' }
IceLibgitRepository class >> libgitErrorHandlerPragmaSelector [
	
	"Pragma selector used to detect methods used as libgit error handlers.
	This selector is mainly used by architectural rules to ensure that libgit is being called correctly."
	^ #libgitErrorHandler
]

{ #category : 'rules' }
IceLibgitRepository class >> libgitErrorHandlerSelector [
	
	"Detect what method is used for handling libgit errors.
	Detection is done through a pragma to allow future renames.
	
	This selector is mainly used by architectural rules to ensure that libgit is being called correctly."
	^ (self methods detect: [ :each |
			each pragmas anySatisfy: [ :pragma | pragma selector = self libgitErrorHandlerPragmaSelector ] ]) selector
]

{ #category : 'rules' }
IceLibgitRepository class >> libgitRepositoryHandleAccessorPragmaSelector [
	
	"Pragma selector used to detect methods allowed to directly access the repository handle. 
	This selector is mainly used by architectural rules to ensure that libgit is being called correctly."
	^ #repositoryHandleAccessor
]

{ #category : 'rules' }
IceLibgitRepository class >> libgitRepositoryHandleAccessors [
	 
	^ self allMethods select: [ :m | m pragmas anySatisfy: [ :p | p selector = self libgitRepositoryHandleAccessorPragmaSelector ] ]
]

{ #category : 'accessing' }
IceLibgitRepository class >> localRepositoriesLocation [

	^ (FileLocator localDirectory / 'iceberg') ensureCreateDirectory
]

{ #category : 'accessing' }
IceLibgitRepository class >> repositoriesLocation [

	^ self shareRepositoriesBetweenImages
		  ifTrue: [ self sharedRepositoriesLocation ]
		  ifFalse: [ self localRepositoriesLocation ]
]

{ #category : 'utilities' }
IceLibgitRepository class >> requiredLibGit2MinimumVersion [
	^ IceSemanticVersion 
		major: 0 
		minor: 25 
		patch: 1
]

{ #category : 'settings' }
IceLibgitRepository class >> settingsOn: aBuilder [

	<systemsettings>
	(aBuilder pickOne: #defaultFileFormatType)
		parentName: #Iceberg;
		target: self;
		defaultValue: #IceLibgitTonelWriter;
		label: 'File format type';
		description: 'Select your preferred file format.';
		domainValues: self formatTypeDomainValues asOrderedCollection.

	(aBuilder setting: #defaultCodeSubdirectory)
		parentName: #Iceberg;
		target: self;
		label: 'Default Code Subdirectory';
		defaultValue: 'src';
		description: 'Select your preferred source code folder name'.

	(aBuilder group: #shareRepositoriesBetweenImages)
		parentName: #Iceberg;
		target: self;
		isActive: false;
		label: 'Share repositories between images';
		description:
			'Check if you want to have your git repositories cloned by default in a single location that is shared between all your Pharo images';
		with: [
				(aBuilder setting: #sharedRepositoriesLocationString)
					target: self;
					type: #Directory;
					defaultValue: (FileLocator home / #iceberg) asFileReference fullName;
					label: 'Location for shared repositories';
					description: 'A directory where you have your git repositories' ]
]

{ #category : 'settings' }
IceLibgitRepository class >> shareRepositoriesBetweenImages [
	^ ShareRepositoriesBetweenImages ifNil: [ ShareRepositoriesBetweenImages := false ]
]

{ #category : 'settings' }
IceLibgitRepository class >> shareRepositoriesBetweenImages: anObject [
	ShareRepositoriesBetweenImages := anObject
]

{ #category : 'settings' }
IceLibgitRepository class >> sharedRepositoriesLocation [

	^ SharedRepositoriesLocation ifNil: [
		  SharedRepositoriesLocation := (FileLocator home / 'iceberg') asFileReference ensureCreateDirectory ]
]

{ #category : 'settings' }
IceLibgitRepository class >> sharedRepositoriesLocation: anObject [
	SharedRepositoriesLocation := anObject
]

{ #category : 'settings' }
IceLibgitRepository class >> sharedRepositoriesLocationString [
	^ self sharedRepositoriesLocation fullName
]

{ #category : 'settings' }
IceLibgitRepository class >> sharedRepositoriesLocationString: aString [
	SharedRepositoriesLocation := aString asFileReference
]

{ #category : 'utilities' }
IceLibgitRepository class >> verifyBackendAvailabilityIfNot: aBlock [
	| presentVersion requiredVersion |
	
	presentVersion := IceSemanticVersion fromArray: LGitLibrary uniqueInstance version.
	requiredVersion := self requiredLibGit2MinimumVersion.	
	requiredVersion <= presentVersion 
		ifFalse: [ ^ aBlock cull: requiredVersion cull: presentVersion ]
]

{ #category : 'API - files' }
IceLibgitRepository >> addFileToIndex: aFile [
	
	self addFilesToIndex: { aFile }
]

{ #category : 'API - files' }
IceLibgitRepository >> addFilesToIndex: aCollection [

	self handleLibgitError: [
		| gitIndex |
		gitIndex := self repositoryHandle index.
		gitIndex
			refresh;
			addAll:
				(aCollection
					collect: [ :each | 
						self assert: each asFileReference isRelative.
						"self assert: (self location resolve: each) exists."
						each asFileReference path pathString ]
					as: Array).
		gitIndex
			writeToDisk;
			free ]
]

{ #category : 'adding' }
IceLibgitRepository >> addTo: aMCRepositoryGroup [ 
	"For now do not add me as an MCRepository"
]

{ #category : 'API - branches' }
IceLibgitRepository >> allBranches [
	
	^ self localBranches, self remoteTrackedBranches
]

{ #category : 'API - accessing' }
IceLibgitRepository >> basicCodeDirectory [
	^ self subdirectory isEmptyOrNil 
		ifTrue: [ self repositoryDirectory ]
		ifFalse: [ self repositoryDirectory / self subdirectory  ].
]

{ #category : 'API - branches' }
IceLibgitRepository >> basicNewBranchNamed: aString [ 

	^ IceGitLocalBranch named: aString inRepository: self
]

{ #category : 'API - branches' }
IceLibgitRepository >> basicNewRemoteBranchNamed: aString [ 

	^ IceGitRemoteBranch named: aString inRepository: self
]

{ #category : 'API - branches' }
IceLibgitRepository >> branchNamed: aString ifPresent: presentBlock ifAbsent: absentBlock [

	self handleLibgitError: [ | found |
		found := self repositoryHandle lookupLocalBranch: aString ifAbsent: [ nil ].
		^ found ifNil: absentBlock ifNotNil: [ presentBlock value: (self basicNewBranchNamed: found name) ] ]
]

{ #category : 'private - changes' }
IceLibgitRepository >> changedFilesBetween: aCommitish and: otherCommitish [
	"Answer a list of files that changed between two commits"

	self handleLibgitError: [ | fromTree toTree diff |
		fromTree := (LGitCommit of: self repositoryHandle fromHexString: aCommitish id) tree.
		toTree := (LGitCommit of: self repositoryHandle fromHexString: otherCommitish id) tree.
		diff := fromTree diffTo: toTree.
		^ diff files ]
]

{ #category : 'API - registry' }
IceLibgitRepository >> checkForRegistryConflicts [
	
	"If the repository has no location, do not check for conflicts."
	self location ifNil: [ ^ self ].
	
	self class registry
		detect: [ :repo | repo location = self location ]
		ifFound: [ :repo | (self origin referencesSameRemoteLocationAs: repo origin)
			ifTrue: [ 
				IceDuplicatedRepository signal: 
					('You already have an Iceberg repository 
at {1} 
and with the same origin URL. 

If you really whant create another one, 
please locate it in a different directory.'
					 format: {self location pathString}) ]
			ifFalse: [
				IceDuplicatedRepository signal: 
					('You already have an Iceberg repository at 
{1} 
but with a different origin URL.

You provided {2} 
and the original repository''s url is {3}.'
					 format: {self location. self origin. repo origin}) ]].
]

{ #category : 'API - working copy' }
IceLibgitRepository >> checkout: aCheckoutStrategy [
	"Refuse before the image changes."

	self checkoutFilesOf: aCheckoutStrategy committish commit strategy: self dryRunStrategy.
	super checkout: aCheckoutStrategy
]

{ #category : 'private - libgit' }
IceLibgitRepository >> checkoutFilesOf: anIceGitCommit strategy: aCheckoutStrategy [
	"Do as git checkout does: keep the changes that are not committed, and refuse, before a file changes, when the commit changes the same files."

	| progress |
	self refuseToLoseChangesWith: anIceGitCommit.
	"Need to keep the reference, if not it is garbage collected. As the options are only passed to a FFI call"
	progress := IceGitCheckoutProgress new.
	self handleLibgitError: [
		self repositoryHandle withReturnHandlerDo: [
			self repositoryHandle
				checkout_treeish: anIceGitCommit libgitCommit
				opts: (LGitCheckoutOptions defaults
						checkoutStrategy: aCheckoutStrategy;
						progressCallback: progress;
						yourself) ] ]
]

{ #category : 'API - working copy' }
IceLibgitRepository >> checkoutFilesWrittenBy: anIceMerge [
	"The merge does not write the modes of the files nor the symbolic links, so let git write them. Leave the other files alone, because they can have changes that are not committed."

	| written paths |
	written := self pathsWrittenBy: anIceMerge.
	"Without paths, git would check out all the files."
	written ifEmpty: [ ^ self ].
	"Need to keep the reference, if not it is garbage collected. As the options are only passed to a FFI call"
	paths := LGitStringArray withAll: written asArray.
	self handleLibgitError: [
		self repositoryHandle checkout_treeish: self headCommit libgitCommit opts: (LGitCheckoutOptions defaults
			 checkoutStrategy: LGitCheckoutStrategyEnum git_checkout_force value | LGitCheckoutStrategyEnum git_checkout_disable_pathspec_match value;
			 prim_paths: paths;
			 yourself) ]
]

{ #category : 'initialization' }
IceLibgitRepository >> close [
	
	handle ifNil: [ ^self ].
	handle free.
]

{ #category : 'API - accessing' }
IceLibgitRepository >> codeDirectory [
	"Code repository might have been deleted or image might have been moved."
	self repositoryDirectory exists
		ifTrue: [ ^ self basicCodeDirectory ]
		ifFalse: [ IceLocalRepositoryMissing signalFor: self ]
]

{ #category : 'private - commits' }
IceLibgitRepository >> commitCache [
	
	^ commitCache ifNil: [ commitCache := LRUCache new maximumWeight: 30  ]
]

{ #category : 'private - commits' }
IceLibgitRepository >> commitFromGitCommit: aLGitCommit [ 
	
	^ self commitCache at: aLGitCommit id hexString ifAbsentPut: [
		
		IceGitCommit new
			id: aLGitCommit id hexString;
			author: aLGitCommit author name;
			datetime: aLGitCommit time asDateAndTime;
			ancestorIds: (aLGitCommit parents collect: [ :parent | parent id hexString ]);
			comment: aLGitCommit message;
			repository: self;
			yourself ]
]

{ #category : 'API - accessing' }
IceLibgitRepository >> commitIdFrom: aLGitCommit [ 
	^ aLGitCommit id hexString
]

{ #category : 'API - accessing' }
IceLibgitRepository >> commitishNamed: aName [
	"Resolve a name in the form of:
	  - a commit hash
	  - a branch name
	  - some other expression such as HEAD or master~1
	and return the corresponding iceberg object for it."

	^ self
		branchNamed: aName
		ifAbsent: [ "If there is a single remote, we can look for the branch in this single remote."
			self remotes size = 1
				ifTrue: [ self remotes anyOne
						remoteBranchNamed: aName
						ifPresent: [ :found | ^ found ]
						ifAbsent: [ "Continue with the revparse" ] ].
			self revparse: aName ]
]

{ #category : 'API - branches' }
IceLibgitRepository >> createBranch: branchName [
	| newBranch |
	"This is really low level and may provoke problems.
	Libgit does not provide an API to change branch when the repository is unborn.
	Instead, we replace the HEAD file adding a reference with the new branch.
			
	This may break other existing refs in the repository."
	self handleLibgitError: [ [ self repositoryHandle isUnborn
				ifTrue: [ (self location / '.git' / 'HEAD')
						ensureDelete;
						writeStreamDo: [ :stream | 
							stream
								nextPutAll: 'ref: refs/heads/';
								nextPutAll: branchName ] ]
				ifFalse: [ newBranch := self repositoryHandle createBranch: branchName target: self repositoryHandle head.
					self repositoryHandle setHead: newBranch ] ]
				on: LGit_GIT_EEXISTS
				do: [ :error | 
					IceBranchAlreadyExistsError new 
						branchName: branchName;
						signal ].
			^ self head ]
]

{ #category : 'API - branches' }
IceLibgitRepository >> createBranch: aString inCommit: anIceGitCommit [
	"Create the branch on the commit, resolving the commit first (see IceRepository>>resolveCommit:)."

	| commit |
	self handleLibgitError: [ (self repositoryHandle isUnborn and: [ anIceGitCommit isNoCommit ]) ifTrue: [ ^ self createBranch: aString ] ].
	commit := self resolveCommit: anIceGitCommit.
	"Refuse before the branch exists. A branch with the name of the unborn head is the head at once, so its files must be on the disk before."
	self checkoutFilesOf: commit strategy: (self head isUnbornBranch
			 ifTrue: [ self safeStrategy ]
			 ifFalse: [ self dryRunStrategy ]).
	self handleLibgitError: [ self repositoryHandle createBranch: aString targetId: (LGitId fromHexString: commit gitRef) force: false ].

	^ (self branchNamed: aString)
		  switch;
		  yourself
]

{ #category : 'API - working copy' }
IceLibgitRepository >> createSourceDirectory [
	(location / self subdirectory) ensureCreateDirectory.
	
	self properties
		fileFormat: self class defaultFileFormat;
		store	
]

{ #category : 'API - registry' }
IceLibgitRepository >> delete [
	"Delete is idempotent. If the repository does not exist, do nothing.
	Otherwise, forget the repository and remove it from the disk.
	Cleanup also the FFI handles."

	"We will forget the repository before"

	self forget.

	self close.

	self assert: self hasHandle not.

	self locationIfPresent: [ :aLocation | aLocation ensureDeleteAll ]
]

{ #category : 'printing' }
IceLibgitRepository >> description [

	^ [ super description ]
		  on: Error
		  do: [
		  self location ifNil: [ 'Not specified location' ] ifNotNil: [ :aLocation | 'Bad location: ' , aLocation path pathString ] ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> directoriesOf: paths [
	"All the directories that hold paths, up to the root"

	| directories |
	directories := Set new.
	paths do: [ :path |
		path withIndexDo: [ :character :position | character = $/ ifTrue: [ directories add: (path first: position - 1) ] ] ].
	^ directories
]

{ #category : 'private - libgit' }
IceLibgitRepository >> directoriesWithUncommittedChanges [
	"Untracked and ignored files count too."

	self handleLibgitError: [
		| paths |
		paths := OrderedCollection new.
		self repositoryHandle index allFilesStatusDo: [ :path :status :payload |
			paths add: path.
			0 ].
		^ self directoriesOf: paths ]
]

{ #category : 'API - packages' }
IceLibgitRepository >> directoryForPackage: mcPackage [
	| package |
	package := self packageNamed: mcPackage name.
	^ self subdirectory isEmptyOrNil
		ifTrue: [ self directoryNameForPackage: package ]
		ifFalse: [ self subdirectory, '/', (self directoryNameForPackage: package) ]
]

{ #category : 'API - packages' }
IceLibgitRepository >> directoryNameForPackage: package [

	^ (self writerClass 
		directoryNameFor: package)
		asString
]

{ #category : 'API - packages' }
IceLibgitRepository >> directoryPathStringForPackage: aMCPackage [ 

	^ self subdirectory isEmptyOrNil 
		ifTrue: [ self directoryNameForPackage: aMCPackage ]
		ifFalse: [ self subdirectory, '/',  (self directoryNameForPackage: aMCPackage) ]
]

{ #category : 'private - remotes' }
IceLibgitRepository >> doRemoveRemote: aRemote [
	self handleLibgitError: [
		(LGitRemote of: self repositoryHandle named: aRemote name)
			lookup;
			delete ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> dryRunStrategy [
	"GIT_CHECKOUT_DRY_RUN, which LGitCheckoutStrategyEnum does not have: find the conflicts and change nothing."

	^ self safeStrategy | (1 << 24)
]

{ #category : 'API - working copy' }
IceLibgitRepository >> fastForwardTo: anIceGitCommit [
	"Check out before the branch moves: the safe checkout compares the files on the disk with the head commit."

	self checkoutFilesOf: anIceGitCommit strategy: self safeStrategy.
	self handleLibgitError: [ (self repositoryHandle lookupLocalBranch: self branch name) setTargetId: (LGitId fromHexString: anIceGitCommit id) ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> free [

	self hasHandle ifFalse: [ ^ self ].

	handle free.
	handle := nil
]

{ #category : 'API - configuration' }
IceLibgitRepository >> getConfigurationGlobal: aBoolean [

	self handleLibgitError: [ | config |
		config := self repositoryHandle config.
		^ aBoolean
			ifTrue: [ config openGlobal ]
			ifFalse: [ config ] ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> handleLibgitError: aBlock [
	"Handle errors while calling libgit.
	The pragma is used to detect this method and verify on architectural rules that it is correctly called"
	<libgitErrorHandler>
	
	aBlock on: LGitCallReturnHandler do: [ :error | error acceptError: (IceLibgitErrorVisitor onContext: self) ]
]

{ #category : 'testing' }
IceLibgitRepository >> hasHandle [

	handle ifNil: [ ^ false ].
	^ handle isNull not
]

{ #category : 'API - tags' }
IceLibgitRepository >> hasTagNamed: aString [ 
	
	^ self tagNames includes: aString
]

{ #category : 'API - accessing' }
IceLibgitRepository >> hasUncommittedFileChanges [
	"Whether a file git tracks differs from the head commit, staged or not. Files git does not track, new or ignored, do not count"

	| untracked changed |
	self isValid ifFalse: [ ^ false ].
	untracked := LGitStatusTypeEnum git_status_wt_new value | LGitStatusTypeEnum git_status_ignored value.
	changed := false.
	self handleLibgitError: [
		self repositoryHandle index allFilesStatusDo: [ :path :status :payload |
			(status bitClear: untracked) = 0 ifFalse: [ changed := true ].
			0 ] ].
	^ changed
]

{ #category : 'API - accessing' }
IceLibgitRepository >> head [
	
	^ self lookupHead
]

{ #category : 'printing' }
IceLibgitRepository >> headDescription [
	
	^ [ super headDescription ] on: Error do: [ 'Bad location' ]
]

{ #category : 'API - accessing' }
IceLibgitRepository >> iceCommitFrom: aGitCommit [
	"The type of 'aCommitish' depends on how each backend internal representation. "

	^ self commitFromGitCommit: aGitCommit
]

{ #category : 'private - initialization' }
IceLibgitRepository >> init [
	"Initialize new repository. This is the equivalent to running in the command line:
	  $ git init
	"

	self initBare: false
]

{ #category : 'initialization' }
IceLibgitRepository >> initBare: isBare [
	(LGitRepository on: self location) initBare: isBare
]

{ #category : 'private - commits' }
IceLibgitRepository >> internalStoreVersion: aMCVersion [
	self writerClass
		forInternalStoreFileOut: aMCVersion 
		on: self
]

{ #category : 'testing' }
IceLibgitRepository >> isCloneOfUrl: aString [

	^ self isMissing not and: [ super isCloneOfUrl: aString ]
]

{ #category : 'testing' }
IceLibgitRepository >> isCodeMissing [
	^ self subdirectory isEmptyOrNil 
		ifTrue: [ self isMissing ]
		ifFalse: [ (self repositoryDirectory / self subdirectory) exists not  ]
]

{ #category : 'testing' }
IceLibgitRepository >> isMissing [
	^ self repositoryDirectory isNil 
		or: [ self repositoryDirectory exists not ]
]

{ #category : 'API - packages' }
IceLibgitRepository >> isModified [
	"We cannot correctly determine if a repository is modified if it is not valid"
	
	^ self isValid and: [ super isModified ]
]

{ #category : 'API - packages' }
IceLibgitRepository >> isPackageExported: anIceSavedPackage [

	| packageLocation |
	packageLocation := self packageLocationFor: anIceSavedPackage.
	^ packageLocation exists and: [ packageLocation hasChildren ]
]

{ #category : 'testing' }
IceLibgitRepository >> isValid [
	self flag: #pharoTodo. "Make this tests more solid"
	^ self isMissing not
]

{ #category : 'API - branches' }
IceLibgitRepository >> localBranches [

	self handleLibgitError: [ 
		self repositoryHandle isUnborn
			ifTrue: [ ^ {self head} ].
		^ OrderedCollection
			new: 10
			streamContents: [ :stream | self repositoryHandle localBranchesDo: [ :br :isLocal | stream nextPut: (self basicNewBranchNamed: br name) ] ] ]
]

{ #category : 'API - accessing' }
IceLibgitRepository >> location [
	^ location
]

{ #category : 'API - accessing' }
IceLibgitRepository >> location: aFileReference [
	location := aFileReference.
	self resetHandle
]

{ #category : 'API - accessing' }
IceLibgitRepository >> locationIfPresent: aBlock [

	^ self locationIfPresent: aBlock ifAbsent: [ self ]
]

{ #category : 'API - accessing' }
IceLibgitRepository >> locationIfPresent: aBlock ifAbsent: absentBlock [

	self location ifNil: [ ^ absentBlock value ].

	^ self location exists
		ifTrue: [ aBlock value: location ]
		ifFalse: [ absentBlock value ]
]

{ #category : 'accessing' }
IceLibgitRepository >> log [
	^ self logClass for: self
]

{ #category : 'API - accessing' }
IceLibgitRepository >> logClass [
	^ IceLog allSubclasses 
		detect: [ :each | each isAvailableFor: self ]
]

{ #category : 'API - history' }
IceLibgitRepository >> lookupCommit: commitId ifAbsent: aBlock [
	^ [ self revparse: commitId ]
		on: NotFound
		do: aBlock
]

{ #category : 'API - accessing' }
IceLibgitRepository >> lookupHead [
	self handleLibgitError: [ | head |
		self repositoryHandle isUnborn
			ifTrue: [ ^ IceGitUnbornBranch inRepository: self ].
		head := self repositoryHandle head.
		^ head isBranch
			ifTrue: [ self basicNewBranchNamed: head name ]
			ifFalse: [ head object asIcebergObjectInRepository: self ] ]
]

{ #category : 'private - monticello' }
IceLibgitRepository >> mcVersionFor: iceVersion [
	[ | commit |
		commit := iceVersion commit libgitCommit.
		^ (iceVersion commit readerClass on: commit iceVersion: iceVersion) version ]
	on: IceMissingRepositoryEntry, LGit_GIT_ENOTFOUND
	do: [ 
		IceVersionDoesNotExist new
			version: iceVersion;
			signal ]
]

{ #category : 'API - accessing' }
IceLibgitRepository >> mergeBaseBetween: aCommitId and: anotherCommitId [
	
	self handleLibgitError: [ ^ (self repositoryHandle
			mergeBaseBetween: (LGitId fromHexString: aCommitId)
			and: (LGitId fromHexString: anotherCommitId)) hexString ]
]

{ #category : 'accessing' }
IceLibgitRepository >> name [

	^ name ifNil: [ name := self obtainRepositoryName ]
]

{ #category : 'API - history' }
IceLibgitRepository >> newCommitWalk [
	^ IceLibgitCommitWalk forRepository: self
]

{ #category : 'private - changes' }
IceLibgitRepository >> newIndex [
	
	^ IceGitIndex on: self
]

{ #category : 'API - commits' }
IceLibgitRepository >> newNoCommit [
	
	^ IceNoCommit repository: self
]

{ #category : 'API - project' }
IceLibgitRepository >> newProjectFromCommit: aCommit [

	^ IceProjectReader readProjectFrom: self
]

{ #category : 'API - accessing' }
IceLibgitRepository >> obtainRepositoryName [
	
	^ self location basename
]

{ #category : 'API - remotes' }
IceLibgitRepository >> origin [
	
	^ self
		remoteNamed: 'origin'
		ifAbsent: [
			IceUndefinedRemote new
				name: 'origin';
				yourself ]
]

{ #category : 'API - packages' }
IceLibgitRepository >> packageLocationFor: anIceSavedPackage [
	| packageLocation directoryName |
	 
	packageLocation := self location.
	self subdirectory ifNotEmpty: [ 
		packageLocation := packageLocation / self subdirectory ].
	directoryName := self writerClass directoryNameFor: anIceSavedPackage.
	packageLocation := packageLocation / directoryName.
	^ packageLocation
]

{ #category : 'private - libgit' }
IceLibgitRepository >> pathsWrittenBy: anIceMerge [
	"The files, and the directories that are written or deleted as a whole, such as the ones of the packages"

	| visitor |
	visitor := IceMergePathsVisitor new
		           index: self newIndex;
		           yourself.
	anIceMerge tree accept: visitor.
	^ visitor paths
]

{ #category : 'private - tags' }
IceLibgitRepository >> peelTag: anIceTag [ 
	self handleLibgitError: [ | lgitRef |
		lgitRef := (self repositoryHandle lookup: 'refs/tags/', anIceTag name).
		^ self lookupCommit: lgitRef targetId hexString ]
]

{ #category : 'API - project' }
IceLibgitRepository >> project [
	
	^ self workingCopy project
]

{ #category : 'API - accessing' }
IceLibgitRepository >> properties [
	^ self workingCopy repositoryProperties
]

{ #category : 'API - properties' }
IceLibgitRepository >> readerClass [
	^ self properties readerClass
]

{ #category : 'private - libgit' }
IceLibgitRepository >> refuseToLoseChangesWith: anIceGitCommit [
	"The safe checkout of libgit only compares the commit with the files on the disk, and it does not look into a directory that becomes a file."

	self handleLibgitError: [
		| head target changed staged directories |
		target := anIceGitCommit libgitCommit tree.
		self repositoryHandle isUnborn ifTrue: [ ^ self refuseToReplaceDirectories: self directoriesWithUncommittedChanges with: target ].
		head := self headCommit libgitCommit tree.
		changed := (head diffTo: target) files.
		changed ifEmpty: [ ^ self ].
		staged := self stagedFilesSince: head.
		self refuseToOverwriteStagedFiles: (changed intersection: staged) with: target.
		directories := self directoriesOf: (changed union: staged).
		self
			refuseToReplaceDirectories:
			(changed select: [ :each | (directories includes: each) or: [ (self location / each) isDirectory ] ])
			with: target ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> refuseToOverwriteStagedFiles: paths with: aTree [
	"A staged change that is not on the disk any more would be lost. It can be the same as in aTree."

	| conflicts |
	paths ifEmpty: [ ^ self ].
	conflicts := paths intersection: (self stagedFilesSince: aTree).
	conflicts ifNotEmpty: [
		IceCheckoutConflictError signal: 'The checkout would overwrite staged changes of ' , (', ' join: conflicts sorted) ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> refuseToOverwriteUncommittedFiles: paths [

	paths ifNotEmpty: [ IceCheckoutConflictError signal: 'The merge would overwrite uncommitted changes of ' , (', ' join: paths sorted) ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> refuseToReplaceDirectories: paths with: aTree [
	"When a directory becomes a file, the safe checkout of libgit deletes the untracked files and the staged changes it holds, or fails after it changed other files. The status reads the whole work tree, so ask for it only when aTree has a file in the place of a directory."

	self handleLibgitError: [
		| replaced conflicts |
		replaced := paths select: [ :each |
			            (aTree entryByPath: each ifAbsent: [ nil ])
				            ifNil: [ false ]
				            ifNotNil: [ :entry | entry type = LGitObjectTypeEnum git_obj_blob ] ].
		replaced ifEmpty: [ ^ self ].
		conflicts := replaced intersection: self directoriesWithUncommittedChanges.
		conflicts ifNotEmpty: [
			IceCheckoutConflictError signal:
				'The checkout would lose changes in directories that become files: ' , (', ' join: conflicts sorted) ] ]
]

{ #category : 'private - remotes' }
IceLibgitRepository >> remoteAt: aString put: aRemote [

	self handleLibgitError: [ self repositoryHandle addRemote: aRemote name url: aRemote url ]
]

{ #category : 'API - branches' }
IceLibgitRepository >> remoteBranchNamed: aString ifPresent: presentBlock ifAbsent: absentBlock [
	
	self handleLibgitError: [ | branchRef |
		branchRef := self repositoryHandle lookupRemoteBranch: aString ifAbsent: [ ^ absentBlock value ].
		presentBlock value: (self basicNewRemoteBranchNamed: branchRef name) ]
]

{ #category : 'API - remotes' }
IceLibgitRepository >> remoteNamed: aName ifAbsent: aBlockClosure [
	
	self handleLibgitError: [ | gitRemote |
	[ gitRemote := (LGitRemote of: self repositoryHandle named: aName) lookup.
	^ (IceGitRemote name: gitRemote remoteName url: gitRemote url)
		localRepository: self;
		yourself ]
		on: LGitObjectNotInitialized
		do: [ ^ aBlockClosure value ] ]
]

{ #category : 'API - branches' }
IceLibgitRepository >> remoteTrackedBranches [
	
	self handleLibgitError: [
		^ OrderedCollection
			new: 10
			streamContents: [ :stream | 
				self repositoryHandle
					remoteBranchesDo: [ :br :isLocal | 
						self assert: isLocal not.
						stream nextPut: (self basicNewRemoteBranchNamed: br name) ] ] ]
]

{ #category : 'API - remotes' }
IceLibgitRepository >> remotes [
	
	LGitLibrary uniqueInstance isAvailable 
		ifFalse: [ 
			'No libgit2 available, skipping.' newLineTrace.
			^ #() ].
	
	self handleLibgitError: [ | gitRemotes |
		self isValid ifFalse: [ ^ #() ].
		gitRemotes := self repositoryHandle allRemotes.
		^ gitRemotes
			collect: [ :each | 
				(IceGitRemote name: each remoteName url: each url)
					localRepository: self;
					yourself ] ]
]

{ #category : 'API - tags' }
IceLibgitRepository >> removeTag: anIceTag [ 
	
	self handleLibgitError: [
		self repositoryHandle git_tag_delete: anIceTag name ]
]

{ #category : 'API - accessing' }
IceLibgitRepository >> repositoryDirectory [
	^ self location
]

{ #category : 'private - libgit' }
IceLibgitRepository >> repositoryHandle [

	<repositoryHandleAccessor>
	self hasHandle ifFalse: [ handle := (LGitRepository on: self location) open ].
	^ handle
]

{ #category : 'private - libgit' }
IceLibgitRepository >> resetHandle [
	handle := nil
]

{ #category : 'API - commits' }
IceLibgitRepository >> revparse: aName [

	self handleLibgitError: [ | gitCommit gitId |
		gitId := (self repositoryHandle revparse: aName) object id.
		gitCommit := LGitCommit of: self repositoryHandle fromId: gitId.
		^ self commitFromGitCommit: gitCommit ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> safeStrategy [
	"GIT_CHECKOUT_SAFE is 1 before libgit2 1.9, and 0 since. LGitCheckoutStrategyEnum has 0, which writes no file in the older versions. The newer versions ignore 1."

	^ 1
]

{ #category : 'API - accessing' }
IceLibgitRepository >> setHead: anIceGitCommitish [

	self checkoutFilesOf: anIceGitCommitish commit strategy: self safeStrategy.
	self handleLibgitError: [
		(anIceGitCommitish isBranch and: [ anIceGitCommitish isLocal ])
			ifTrue: [ self repositoryHandle setHead: (self repositoryHandle lookupLocalBranch: anIceGitCommitish gitRef) ]
			ifFalse: [ self repositoryHandle setHeadDetached: anIceGitCommitish commit libgitCommit ].
		self repositoryHandle cleanUpState ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> stagedFilesSince: aTree [

	self handleLibgitError: [
		| gitIndex |
		gitIndex := self repositoryHandle index
			            refresh;
			            yourself.
		^ ((LGitDiff of: self repositoryHandle)
			   diffTree: aTree toIndex: gitIndex;
			   yourself) files ]
]

{ #category : 'API - accessing' }
IceLibgitRepository >> subdirectory [
	^ self project sourceDirectory
]

{ #category : 'API - accessing' }
IceLibgitRepository >> subdirectory: aString [ 
	
	self project sourceDirectory: aString
]

{ #category : 'API - accessing' }
IceLibgitRepository >> subdirectoryPath [
	
	"API compatible both with Pharo6 and Pharo7.
	This could be replaced by the Pharo7 API
	
	RelativePath with: self subdirectory
	"
	^ RelativePath withAll: (RelativePath canonicalizeElements: ($/ split: self subdirectory))
]

{ #category : 'API - accessing' }
IceLibgitRepository >> subdirectoryReference [
	
	^ self location resolve: self subdirectoryPath
]

{ #category : 'API - tags' }
IceLibgitRepository >> tags [
	self handleLibgitError: [ 
		^ self repositoryHandle tags
			collect: [ :each | 
				IceTag named: each inRepository: self ] ]
]

{ #category : 'private - libgit' }
IceLibgitRepository >> uncommittedFiles [
	"The files that differ from the head commit, staged or not, and the untracked ones. Ignored files do not count."

	| paths |
	paths := OrderedCollection new.
	self handleLibgitError: [
		self repositoryHandle index allFilesStatusDo: [ :path :status :payload |
			status = LGitStatusTypeEnum git_status_ignored value ifFalse: [ paths add: path ].
			0 ] ].
	^ paths
]

{ #category : 'validation' }
IceLibgitRepository >> validateCanFastForwardTo: anIceGitCommit [

	[ self checkoutFilesOf: anIceGitCommit strategy: self dryRunStrategy ]
		on: IceCheckoutConflictError
		do: [ :error | "libgit only gives the number of conflicts."
			self refuseToOverwriteUncommittedFiles: ((self headCommit libgitCommit tree diffTo: anIceGitCommit libgitCommit tree) files intersection: self uncommittedFiles).
			error pass ]
]

{ #category : 'validation' }
IceLibgitRepository >> validateCanWriteMerge: anIceMerge [
	"A merge writes whole packages, so a change in a file of a package that it writes would be lost even if the merge does not change this file. The files that the Finder of macOS creates in the directories hold nothing to keep."

	| written writtenOrParents |
	written := self pathsWrittenBy: anIceMerge.
	writtenOrParents := written union: (self directoriesOf: written).
	self refuseToOverwriteUncommittedFiles: (self uncommittedFiles select: [ :path |
		 (path endsWith: '.DS_Store') not and: [ (writtenOrParents includes: path) or: [ (self directoriesOf: { path }) anySatisfy: [ :directory | written includes: directory ] ] ] ])
]

{ #category : 'API - accessing' }
IceLibgitRepository >> writerClass [
	^ self project writerClass
]
