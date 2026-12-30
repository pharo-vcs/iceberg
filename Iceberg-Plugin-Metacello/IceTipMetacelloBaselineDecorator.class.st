"
A decorator to react to the fact that a package is a Baseline
"
Class {
	#name : 'IceTipMetacelloBaselineDecorator',
	#superclass : 'IceTipDecorator',
	#category : 'Iceberg-Plugin-Metacello-Plugin',
	#package : 'Iceberg-Plugin-Metacello',
	#tag : 'Plugin'
}

{ #category : 'accessing' }
IceTipMetacelloBaselineDecorator >> iconNameForPackage: aPackage [

	(self isBaseline: aPackage) ifFalse: [ ^ nil ].
	
	^ (self isLocked: aPackage)
		ifTrue: [ #smallLock ]
		ifFalse: [ #package ]
]

{ #category : 'testing' }
IceTipMetacelloBaselineDecorator >> isBaseline: aPackage [
	
	^ aPackage name beginsWith: 'BaselineOf'
]

{ #category : 'testing' }
IceTipMetacelloBaselineDecorator >> isLocked: aPackage [

	^ MetacelloProjectRegistry registrationNamed: aPackage name ifPresent: [ :registration | registration locked ] ifAbsent: [ false ]
]
