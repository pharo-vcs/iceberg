"
I'm a tool to ask the full history of a method (based on tonel file format).
"
Class {
	#name : 'IceLibgitTonelLog',
	#superclass : 'IceLog',
	#category : 'Iceberg-Libgit-Tonel-Log',
	#package : 'Iceberg-Libgit-Tonel',
	#tag : 'Log'
}

{ #category : 'testing' }
IceLibgitTonelLog class >> isAvailableFor: aRepository [
	^ aRepository writerClass id = #tonel
]

{ #category : 'private' }
IceLibgitTonelLog >> basepathOf: aPath [ 
	^ aPath copyAfterLast: $/
]

{ #category : 'private' }
IceLibgitTonelLog >> definitionFor: aMethod path: aPath commit: aCommit [
	^ ((IceLibgitTonelLogReader fileName: aPath on: aCommit)
		package: aMethod package mcPackage;
		packageDirectory: (self repository directoryPathStringForPackage: aMethod package);
		definitions)
		detect: [ :each | self isDefinition: each of: aMethod ]
		ifNone: [  "not found, return 'NULL' object: compare will fail anyway"
			MCMethodDefinition
				className: aMethod origin name
				selector: aMethod selector
				category: #''
				timeStamp: nil
				source: '' ]
]

{ #category : 'private' }
IceLibgitTonelLog >> fileNameForMethod: aMethod [

	| path |
	path := OrderedCollection new.
	self repository subdirectory ifNotEmpty: [ :subDir | path add: subDir ].
	path add: (self tonelPackageName: aMethod package).
	path add: (self tonelMethodClassOrTraitName: aMethod).

	^ String streamContents: [ :stream | path do: [ :elem | stream nextPutAll: elem asString ] separatedBy: [ stream nextPutAll: '/' ] ]
]

{ #category : 'private' }
IceLibgitTonelLog >> isDefinition: aDefinition of: aMethod [
	"Whether aDefinition, read from a commit, defines aMethod: a method definition of its selector, on its side. The side is the definition's own: the method it defined may no longer exist in the image, so it cannot be looked up there."

	^ aDefinition isMethodDefinition and: [ aDefinition selector = aMethod selector and: [ aDefinition classIsMeta = aMethod isClassSide ] ]
]

{ #category : 'private' }
IceLibgitTonelLog >> toFileName: aMethod [
	^ self fileNameForMethod: aMethod
]

{ #category : 'private' }
IceLibgitTonelLog >> tonelClassExtension: aClass [
	aClass isTrait ifTrue: [ ^ '.trait' ].
	^ '.class'
]

{ #category : 'private' }
IceLibgitTonelLog >> tonelClassOrTraitName: aClass [
	^ aClass name, (self tonelClassExtension: aClass), '.st'
]

{ #category : 'private' }
IceLibgitTonelLog >> tonelMethodClassExtension: aMethod [
	aMethod isExtension ifTrue: [ ^ '.extension' ].
	aMethod origin isTrait ifTrue: [ ^ '.trait' ].
	^ '.class'
	
]

{ #category : 'private' }
IceLibgitTonelLog >> tonelMethodClassOrTraitName: aMethod [
	^ aMethod origin instanceSide name, (self tonelMethodClassExtension: aMethod), '.st'
	
	
]

{ #category : 'private' }
IceLibgitTonelLog >> tonelPackageName: aPackage [
	^ aPackage name	
]
