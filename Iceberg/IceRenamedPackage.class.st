"
I remember what a working copy listed before a package of the image was renamed, until the rename is committed or undone. However many times the package is renamed, there is one of me for it.

## Variables

### Instance variables

- **package** (`Package`): the renamed package of the image.
- **oldName** (`Symbol`): its name before its first rename.
- **oldPackage** (`IcePackage` or nil): what the working copy listed with the old name.
- **hiddenPackage** (`IcePackage` or nil): what the working copy listed with the current name, for a package that was not loaded.
"
Class {
	#name : 'IceRenamedPackage',
	#superclass : 'Object',
	#instVars : [
		'package',
		'oldName',
		'oldPackage',
		'hiddenPackage'
	],
	#category : 'Iceberg-Core',
	#package : 'Iceberg',
	#tag : 'Core'
}

{ #category : 'instance creation' }
IceRenamedPackage class >> package: aPackage oldName: aName oldPackage: anIcePackage [

	^ self new
		  package: aPackage oldName: aName oldPackage: anIcePackage;
		  yourself
]

{ #category : 'accessing' }
IceRenamedPackage >> hiddenPackage [

	^ hiddenPackage
]

{ #category : 'accessing' }
IceRenamedPackage >> hiddenPackage: anIcePackage [

	hiddenPackage := anIcePackage
]

{ #category : 'testing' }
IceRenamedPackage >> isInCycleOf: renames [
	"Answer whether my old name is used by one of the other renames, whose old name is used by another one, and so on until me"

	| next |
	next := self.
	renames size timesRepeat: [
		next := renames
			        detect: [ :each | each name = next oldName and: [ each ~~ next ] ]
			        ifNone: [ ^ false ].
		next == self ifTrue: [ ^ true ] ].
	^ false
]

{ #category : 'testing' }
IceRenamedPackage >> isInImage [

	^ self packageOrganizer hasPackage: package
]

{ #category : 'testing' }
IceRenamedPackage >> isOldNameFree [

	^ (self packageOrganizer hasPackage: oldName) not
]

{ #category : 'testing' }
IceRenamedPackage >> isRename [
	"Answer whether something of the working copy still has to change: the package has another name than at first, and one of its two names was listed"

	^ self name ~= oldName and: [ oldPackage isNotNil or: [ hiddenPackage isNotNil ] ]
]

{ #category : 'accessing' }
IceRenamedPackage >> name [

	^ package name
]

{ #category : 'accessing' }
IceRenamedPackage >> oldName [

	^ oldName
]

{ #category : 'accessing' }
IceRenamedPackage >> oldPackage [

	^ oldPackage
]

{ #category : 'accessing' }
IceRenamedPackage >> package [

	^ package
]

{ #category : 'initialization' }
IceRenamedPackage >> package: aPackage oldName: aName oldPackage: anIcePackage [

	package := aPackage.
	oldName := aName.
	oldPackage := anIcePackage
]
