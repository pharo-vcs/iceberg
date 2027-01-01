"
I represent a change coming from the image (in contrast to a change coming from git). I know the changed file and I can be visited to define the create a more detailed diff.
"
Class {
	#name : 'IceImageChange',
	#superclass : 'IceChange',
	#instVars : [
		'package'
	],
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'accessing - packages' }
IceImageChange class >> package: anIcePackage [ 
	
	^ self new
		package: anIcePackage;
		yourself
]

{ #category : 'visiting' }
IceImageChange >> accept: aVisitor [
	
	^ aVisitor visitImageChange: self
]

{ #category : 'displaying' }
IceImageChange >> displayingProgressString [
	^ 'Comparing image changes of ' , self package name
]

{ #category : 'accessing' }
IceImageChange >> package [
	^ package
]

{ #category : 'accessing' }
IceImageChange >> package: anIcePackage [ 
	package := anIcePackage
]
