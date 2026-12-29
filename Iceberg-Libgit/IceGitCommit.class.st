"
I am a commit of a git repository, read through libgit. I keep the data of the commit, so I can answer it without opening the repository again.

## Variables

### Instance variables

- **id** (`String`): the SHA of the commit.
- **author** (`String`): the name of the author.
- **datetime** (`DateAndTime`): the date of the commit.
- **ancestorIds** (`Collection` of `String`): the SHAs of the parent commits.
- **comment** (`String`): the commit message.
- **packageNamesCache** (`Collection` of `String`): the names of the packages of the commit, computed when first asked.
- **writerClass** (`Class`): the writer of the file format of the commit.
- **readerClass** (`Class`): the reader of the file format of the commit.
"
Class {
	#name : 'IceGitCommit',
	#superclass : 'IceCommit',
	#instVars : [
		'id',
		'author',
		'datetime',
		'ancestorIds',
		'comment',
		'packageNamesCache',
		'writerClass',
		'readerClass'
	],
	#category : 'Iceberg-Libgit-Core',
	#package : 'Iceberg-Libgit',
	#tag : 'Core'
}

{ #category : 'comparing' }
IceGitCommit >> = aGitCommit [

	(aGitCommit isKindOf: self species)
		ifFalse: [ ^ false ].
	^ self id = aGitCommit id
]

{ #category : 'accessing' }
IceGitCommit >> ancestorIds [

	^ ancestorIds
]

{ #category : 'accessing' }
IceGitCommit >> ancestorIds: aCollection [ 
	ancestorIds := aCollection
]

{ #category : 'API - history' }
IceGitCommit >> ancestors [
	
	^ ancestorIds collect: [ :each | repository lookupCommit: each ]
]

{ #category : 'accessing' }
IceGitCommit >> author [
	^ author
]

{ #category : 'accessing' }
IceGitCommit >> author: aString [ 
	author := aString
]

{ #category : 'API - changes' }
IceGitCommit >> changesFromCommit: anIceGitCommit [ 
	|  files |
	files := self repository changedFilesBetween: anIceGitCommit and: self.
	^ files collect: [ :each | IceGitChange on: each ]
]

{ #category : 'accessing' }
IceGitCommit >> comment [
	^ comment
]

{ #category : 'accessing' }
IceGitCommit >> comment: aString [ 
	comment := aString
]

{ #category : 'ancestry' }
IceGitCommit >> commonAncestorWithCommit: anIceGitCommit [
	
	repository handleLibgitError: [ | mergeBaseId |
		mergeBaseId := [ (self repositoryHandle
			mergeBaseBetween: (LGitId fromHexString: self id)
			and: (LGitId fromHexString: anIceGitCommit id)) hexString ]
			on: LGit_GIT_ENOTFOUND
			do: [ nil ].
		^ mergeBaseId ifNotNil: [ self repository lookupCommit: mergeBaseId ] ]
]

{ #category : 'API - tags' }
IceGitCommit >> createTag: aString [ 

	self repository handleLibgitError: [ 
		self repositoryHandle
			createTag: aString
			targetId: self libgitCommit id
			force: false.
		^ IceTag
			named: aString
			inRepository: self repository ]
]

{ #category : 'accessing' }
IceGitCommit >> datetime [
	^ datetime
]

{ #category : 'accessing' }
IceGitCommit >> datetime: aDateAndTime [ 
	datetime := aDateAndTime
]

{ #category : 'accessing' }
IceGitCommit >> entryByPath: aString [ 
	
	repository handleLibgitError: [ ^ (LGitCommit of: self repositoryHandle fromHexString: self id) entryByPath: aString ]
]

{ #category : 'accessing' }
IceGitCommit >> fetchPackageNames [

	| dir |
	dir := self fileSystem resolve: (self project sourceDirectory).
		
	dir exists ifFalse: [ ^ #() ].
	
	^ dir children
		select: [ :each | self writerClass isValidPackage: each ]
		thenCollect: [ :each | self writerClass packageNameFromDirectory: each ]
]

{ #category : 'accessing' }
IceGitCommit >> fileSystem [
	
	^ (FileSystem onGitCommit: self libgitCommit) root
]

{ #category : 'accessing' }
IceGitCommit >> gitRef [
	
	^ self id
]

{ #category : 'testing' }
IceGitCommit >> hasMultipleAncestors [
	| ancestors |
	"using ancestorsIds because ancestors will instantiate parents and is slower"
	ancestors := self ancestorIds.
	^ ancestors isNotNil 
		and: [ ancestors size > 1 ]
]

{ #category : 'comparing' }
IceGitCommit >> hash [

	^ self id hash
]

{ #category : 'accessing' }
IceGitCommit >> id [
	^ id
]

{ #category : 'accessing' }
IceGitCommit >> id: aString [ 
	id := aString
]

{ #category : 'API - history' }
IceGitCommit >> isParentOf: aCommit [
	"libgit finds our merge base without reading my whole history. It is aCommit when aCommit is in my history."

	repository handleLibgitError: [
		self libgitCommit. "Signals an error when the clone does not have me"
		[ LGitCommit of: self repositoryHandle fromHexString: aCommit id ]
			on: LGit_GIT_ENOTFOUND
			do: [ ^ false ] ].
	^ [ (repository mergeBaseBetween: self id and: aCommit id) = aCommit id ]
		  on: NotFound
		  do: [ false ]
]

{ #category : 'private' }
IceGitCommit >> libgitCommit [
	
	repository handleLibgitError: [ ^ LGitCommit of: self repositoryHandle fromHexString: self id ]
]

{ #category : 'API - packages' }
IceGitCommit >> packageNames [
	
	^ self repository commitsInPackageCache
		at: self
		ifAbsentPut: [ self fetchPackageNames ]
]

{ #category : 'API - project' }
IceGitCommit >> project [

	^ [ IceProjectReader readProjectFrom: self ] on: NotFound do: [ self projectOfMissingCommit ]
]

{ #category : 'private' }
IceGitCommit >> projectOfMissingCommit [
	"I am missing from the local clone, for example because the image comes from a CI or because the clone was rebased. A remote might have me, so fetch and try again. If I am still missing, the working copy refers to me as an unknown commit: Iceberg then shows that a fetch is required instead of failing, and the next fetch that finds me repairs the working copy (see IceRepository>>#postFetch)."

	| workingCopy |
	workingCopy := self repository workingCopy.
	(workingCopy referenceCommit isUnknownCommit and: [ workingCopy referenceCommit id = self id ]) ifTrue: [ ^ self repository newUnbornProject ].

	[ self repository fetch ] on: Error do: [ :error | "The remotes can be unreachable. I am then reported as unknown." ].

	^ [ IceProjectReader readProjectFrom: self ] on: NotFound do: [
		  workingCopy referenceCommit = self ifTrue: [ workingCopy referenceCommit: (self repository lookupCommit: self id) ].
		  self repository newUnbornProject ]
]

{ #category : 'API - properties' }
IceGitCommit >> readerClass [

	^ readerClass ifNil: [ readerClass := self properties readerClass ]
]

{ #category : 'accessing' }
IceGitCommit >> repositoryHandle [
	
	<repositoryHandleAccessor>
	^ repository repositoryHandle
]

{ #category : 'API - packages' }
IceGitCommit >> resetPackageCache [
	
	packageNamesCache := nil.
]

{ #category : 'accessing' }
IceGitCommit >> snapshotFor: package [ 
	^ [ (self repository mcVersionFor: (self versionFor: package)) snapshot ]
		on: IceVersionDoesNotExist 
		do: [ :e | MCSnapshot empty ]
]

{ #category : 'accessing' }
IceGitCommit >> timeStamp [
	^ self datetime
]

{ #category : 'API - properties' }
IceGitCommit >> writerClass [

	^ writerClass ifNil: [ writerClass := self properties writerClass ]
]
