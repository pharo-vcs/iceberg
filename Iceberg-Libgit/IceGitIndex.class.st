"
I am the git index of an `IceLibgitRepository`: I write the files of a commit to disk, add them to the libgit index and create the commit. `IceLibgitRepository>>#newIndex` creates me.

## Variables

### Instance variables

- **modifiedFilePaths** (`Set` of `RelativePath`): the paths written since I was created, which I add to the libgit index.
- **fileModes** (`Dictionary` of `RelativePath` to `Integer`): the git modes to commit for the files whose mode is known.
"
Class {
	#name : 'IceGitIndex',
	#superclass : 'IceIndex',
	#instVars : [
		'modifiedFilePaths',
		'fileModes'
	],
	#category : 'Iceberg-Libgit-Core',
	#package : 'Iceberg-Libgit',
	#tag : 'Core'
}

{ #category : 'adding' }
IceGitIndex >> addPackage: anIcePackageDefinition [ 
	
	| pathSegments |
	pathSegments := repository subdirectoryPath segments asOrderedCollection.
	pathSegments add: (repository writerClass directoryNameFor: anIcePackageDefinition).	
	self addPath: (RelativePath withAll: pathSegments)
]

{ #category : 'storing' }
IceGitIndex >> addPath: aPath [

	modifiedFilePaths add: aPath
]

{ #category : 'operations' }
IceGitIndex >> addToGitIndex [
	"Without paths, git would add all the files, with their changes that are not part of the commit."

	modifiedFilePaths ifNotEmpty: [ repository addFilesToIndex: modifiedFilePaths ]
]

{ #category : 'API - committing' }
IceGitIndex >> commitWithMessage: message andParents: parentCommits [
	
	repository handleLibgitError: [ | signature commitId tree |
		self addToGitIndex.
		[ signature := self repositoryHandle defaultSignature ]
			on: LGit_GIT_ENOTFOUND, LGit_GIT_ERROR
			do: [ :e | IceGitUsernameOrEmailNotFound guessKind: e ifNot: [ e pass ] ].
		tree := self writeTree.
		commitId := (LGitCommitBuilder of: self repositoryHandle)
			tree: tree;
			message: message withUnixLineEndings "FFI is expecting an string";
			parents:
				(self repositoryHandle isUnborn
					ifTrue: [ #() ]
					ifFalse: [ self libGitCommitsFrom: self repositoryHandle for: parentCommits ]);
			"'HEAD' branch could not exist yet. No problem, libgit will create it, 
				but we have to remember it to notify the frontend."
				updateReference:
				([ self repositoryHandle head name ]
					on: LGit_GIT_EUNBORNBRANCH
					do: [ repository branch gitRef ]);
			author: signature;
			committer: signature;
			writeCommit;
			commitId.
		^ repository commitFromGitCommit: (LGitCommit of: self repositoryHandle fromId: commitId)]
]

{ #category : 'accessing' }
IceGitIndex >> includes: aRelativePath [ 
	
	^ modifiedFilePaths includes: aRelativePath
]

{ #category : 'initialization' }
IceGitIndex >> initialize [

	super initialize.
	modifiedFilePaths := Set new.
	fileModes := Dictionary new
]

{ #category : 'testing' }
IceGitIndex >> isEmpty [
	
	^ modifiedFilePaths isEmpty
]

{ #category : 'API - committing' }
IceGitIndex >> libGitCommitsFrom: aLGitRepository for: aListOfCommitish [
	^ aListOfCommitish collect: 
		[ :commitish | 
		LGitCommit of: aLGitRepository fromId: (LGitId fromHexString: commitish id) ]
]

{ #category : 'accessing' }
IceGitIndex >> modifiedFilePaths [

	^ modifiedFilePaths
]

{ #category : 'storing' }
IceGitIndex >> removeFileDefinition: anIceFileDefinition [ 
	
	(repository location resolve: anIceFileDefinition path)
		ensureDelete.

	self addPath: anIceFileDefinition path
]

{ #category : 'accessing' }
IceGitIndex >> repositoryHandle [
	
	<repositoryHandleAccessor>
	^ repository repositoryHandle
]

{ #category : 'storing' }
IceGitIndex >> storeFileDefinition: anIceFileDefinition [ 
	
	(repository location resolve: anIceFileDefinition path)
		ensureDelete;
		binaryWriteStreamDo: [ :writeStream |
			writeStream nextPutAll: anIceFileDefinition binaryContents ].

	self addPath: anIceFileDefinition path
]

{ #category : 'storing' }
IceGitIndex >> storeMCVersion: aMCVersion [ 

	| pathSegments |
	repository internalStoreVersion: aMCVersion.
	pathSegments := OrderedCollection new.
	repository subdirectory
		ifNotEmpty: [ :directory | pathSegments add: directory ].
	pathSegments add: (repository writerClass directoryNameFor: aMCVersion package).
	
	self addPath: (RelativePath withAll: pathSegments)
]

{ #category : 'storing' }
IceGitIndex >> storeMode: anInteger ofPath: aPath [
	"Commit the file with this mode. A mode that is not known is nil: git then takes it from the disk."

	anInteger ifNotNil: [ fileModes at: aPath put: anInteger ]
]

{ #category : 'storing' }
IceGitIndex >> storeVersion: aMCVersion [ 
	
	repository internalStoreVersion: aMCVersion
]

{ #category : 'updating' }
IceGitIndex >> updateDiskWorkingCopy: anIceDiff [
	anIceDiff tree
		accept:
			(IceGitWorkingCopyUpdateVisitor new
				repository: repository;
				index: self;
				diff: anIceDiff)
]

{ #category : 'operations' }
IceGitIndex >> writeTree [
	"Answer the tree to commit, made of the entries of the libgit index.
	Libgit takes the modes of the files from the disk, where a symbolic link is written as a regular file, and where Windows has no execute permission. So I set the modes I know in the tree, then in the index, which would otherwise undo them in the next commit."

	repository handleLibgitError: [ | index tree builder |
		index := self repositoryHandle index.
		tree := LGitTree of: self repositoryHandle fromId: index writeTreeAndReturnOid.
		builder := IceLibgitTreeBuilder on: tree.
		fileModes keysAndValuesDo: [ :path :mode | | entry |
			entry := tree entryByPath: path pathString ifAbsent: [ nil ].
			(entry isNil or: [ entry fileMode value = mode ]) ifFalse: [
				(builder entryByPath: path parent pathString) setMode: mode ofEntry: entry ] ].
		builder hasChanges ifTrue: [
			tree := builder buildTree.
			index
				readTree: tree;
				writeToDisk ].
		index free.
		^ tree ]
]
