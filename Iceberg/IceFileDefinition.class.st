"
I represent a file inside the iceberg repository. 

My contents are the contents of the file, utf8 decoded.

My mode is the integer git keeps for the file in the tree of a commit: `8r100644` for a regular file, `8r100755` for an executable one, `8r120000` for a symbolic link, whose contents are the path of its target.
It is nil when I do not come from a commit, since the disk cannot always tell it: Windows has no execute permission. An unknown mode is equal to any other.

See my superclasses for more information.
"
Class {
	#name : 'IceFileDefinition',
	#superclass : 'IceFileSystemDefinition',
	#instVars : [
		'contents',
		'mode'
	],
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'instance creation' }
IceFileDefinition class >> named: aString path: aPath contents: contents [
	
	^ (self named: aString path: aPath)
		basicContents: contents
		yourself
]

{ #category : 'instance creation' }
IceFileDefinition class >> named: aString path: aPath fileReference: aFileReference [
	^ self
		named: aString
		path: aPath
		contents: (aFileReference binaryReadStreamDo: [ :each | each upToEnd ])
]

{ #category : 'comparing' }
IceFileDefinition >> = anotherDefinition [

	^ super = anotherDefinition and: [ contents = anotherDefinition basicContents and: [ self hasSameModeAs: anotherDefinition ] ]
]

{ #category : 'visiting' }
IceFileDefinition >> accept: aVisitor [
	
	^ aVisitor visitFileNode: self
]

{ #category : 'comparing' }
IceFileDefinition >> basicContents [

	^ contents
]

{ #category : 'accessing' }
IceFileDefinition >> basicContents: anObject [

	contents := anObject
]

{ #category : 'merging' }
IceFileDefinition >> changesOnlyModeOf: aDefinition [

	^ (self hasSameFileContentsAs: aDefinition) and: [ self isRegularFile and: [ aDefinition isRegularFile ] ]
]

{ #category : 'accessing' }
IceFileDefinition >> contents [
	"Contents for display purposes.
	If the file is binary (or could not detect as utf8 file) then just return an hexa dump representation of the contents
	If the file is in utf8 decode it and show the text"

	^ self isBinary
		ifTrue: [
			String streamContents: [ :stream |
				contents size > 4096 ifTrue: [
					stream
						nextPutAll: 'Binary file (';
						print: contents size;
						nextPutAll: ' bytes, sha256: ';
						nextPutAll: ((SHA256 hashMessage: contents) hex copyFrom: 1 to: 12);
						nextPutAll: ', showing first 4096 bytes)';
						cr ].
				contents hexDumpOn: stream max: 4096 ] ]
		ifFalse: [ contents utf8Decoded ]
]

{ #category : 'accessing' }
IceFileDefinition >> contents: anObject [

	contents := anObject
]

{ #category : 'comparing' }
IceFileDefinition >> hasSameFileContentsAs: aDefinition [

	^ aDefinition isFileDefinition and: [ contents = aDefinition basicContents ]
]

{ #category : 'comparing' }
IceFileDefinition >> hasSameModeAs: aFileDefinition [
	"A mode that is not known does not count as a change."

	^ mode isNil or: [ aFileDefinition mode isNil or: [ mode = aFileDefinition mode ] ]
]

{ #category : 'comparing' }
IceFileDefinition >> hash [
	
	^ self contents hash
]

{ #category : 'testing' }
IceFileDefinition >> isBinary [
	
	[contents utf8Decoded] on: ZnInvalidUTF8 do: [ ^ true ].
	^ false
]

{ #category : 'testing' }
IceFileDefinition >> isFileDefinition [
	
	^ true
]

{ #category : 'testing' }
IceFileDefinition >> isRegularFile [
	"Whether git knows me as a file, executable or not, and not as a symbolic link."

	^ mode isNotNil and: [ (mode bitAnd: 8r170000) = 8r100000 ]
]

{ #category : 'merging' }
IceFileDefinition >> mergeModeOf: aDefinition from: baseDefinition [
	"Git merges the execute permission apart from the contents. If only the other side changed it since the base, answer a copy of me with that change.
	The other modes say what the contents are, such as the target of a symbolic link, so they are never mixed."

	({ self. aDefinition. baseDefinition } allSatisfy: [ :each | each isFileDefinition and: [ each isRegularFile ] ]) ifFalse: [ ^ self ].
	^ (mode = baseDefinition mode and: [ aDefinition mode ~= mode ])
		  ifTrue: [ self copy mode: aDefinition mode; yourself ]
		  ifFalse: [ self ]
]

{ #category : 'accessing' }
IceFileDefinition >> mode [

	^ mode
]

{ #category : 'accessing' }
IceFileDefinition >> mode: anInteger [

	mode := anInteger
]

{ #category : 'patching' }
IceFileDefinition >> removeFrom: aVisitor [ 
	aVisitor removeFile: self
]
