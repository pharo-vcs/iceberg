"
I am the change of a package between two commits of an `IceMemoryRepository`. `IceMemoryCommit>>#changesFromCommit:` creates me.

## Variables

### Instance variables

- **package** (`IcePackage`): the changed package.
"
Class {
	#name : 'IceMemoryChange',
	#superclass : 'IceChange',
	#instVars : [
		'package'
	],
	#category : 'Iceberg-Memory-Core',
	#package : 'Iceberg-Memory',
	#tag : 'Core'
}

{ #category : 'instance creation' }
IceMemoryChange class >> on: anIcePackage [ 
	
	^ self new
		package: anIcePackage;
		yourself
]

{ #category : 'visiting' }
IceMemoryChange >> accept: aVisitor [
	
	aVisitor visitMemoryChange: self
]

{ #category : 'displaying' }
IceMemoryChange >> displayingProgressString [
	^ 'Comparing memory changes of ' , self package name
]

{ #category : 'accessing' }
IceMemoryChange >> package [
	^ package
]

{ #category : 'accessing' }
IceMemoryChange >> package: anIcePackage [
	
	package := anIcePackage
]
