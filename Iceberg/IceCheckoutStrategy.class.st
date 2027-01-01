"
I'm a general strategy to perform checkouts. 
In Pharo, checkouts are a lot more complicated than a simple checkout in file system, since we have packages installed that corresponds with the commit of reference.
Doing a checkout then means also introduce new versions into the image, and there are different possible strategies to perform this task in a safe way. 
My children will implement method #checkoutPackagesOn: to perform this task.
"
Class {
	#name : 'IceCheckoutStrategy',
	#superclass : 'Object',
	#instVars : [
		'committish',
		'diff'
	],
	#category : 'Iceberg-Core',
	#package : 'Iceberg',
	#tag : 'Core'
}

{ #category : 'accessing' }
IceCheckoutStrategy class >> allStrategies [

	^ (self allSubclasses sorted: [ :a :b | a order < b order ])
		  select: [ :e | e canBeUsedFromUI ]
		  thenCollect: [ :e | e new ]
]

{ #category : 'accessing' }
IceCheckoutStrategy class >> canBeUsedFromUI [

	^ true
]

{ #category : 'accessing' }
IceCheckoutStrategy class >> order [
	^ self subclassResponsibility
]

{ #category : 'checkout' }
IceCheckoutStrategy >> checkoutOn: anIceWorkingCopy [ 
	
	self subclassResponsibility
]

{ #category : 'accessing' }
IceCheckoutStrategy >> commitish: aCommittish [
	
	committish := aCommittish
]

{ #category : 'accessing' }
IceCheckoutStrategy >> committish [

	^ committish
]

{ #category : 'accessing' }
IceCheckoutStrategy >> committish: aCommittish [
	
	committish := aCommittish
]

{ #category : 'accessing' }
IceCheckoutStrategy >> diff [
	
	^ diff ifNil: [ 
		diff := committish diffTo: self workingCopy ].
]

{ #category : 'accessing' }
IceCheckoutStrategy >> diff: anIceDiff [ 
	
	diff := anIceDiff
]

{ #category : 'accessing' }
IceCheckoutStrategy >> diffToLoad [
	"My diff has a package that is not committed yet as a removed one, but it must stay in the image"

	| added |
	added := self workingCopy addedPackages reject: [ :each | committish commit includesPackageNamed: each name ].
	added ifEmpty: [ ^ self diff ].
	^ self diff copyWithoutPackagesNamed: (added collect: [ :each | each name ])
]

{ #category : 'testing' }
IceCheckoutStrategy >> isLoadAlreadyLoadedStrategy [
	
	^ false
]

{ #category : 'checkout' }
IceCheckoutStrategy >> markCommittedPackagesAsCleanIn: anIceWorkingCopy [

	anIceWorkingCopy markAsCleanPackagesThat: [ :each | committish commit includesPackageNamed: each name ]
]

{ #category : 'accessing' }
IceCheckoutStrategy >> repository [

	^ committish repository
]

{ #category : 'checkout' }
IceCheckoutStrategy >> restoreOldPackageNamesIn: anIceWorkingCopy [
	"The packages renamed since the last commit have their old names in the commit that I check out. A diff computed with the new names is out of date."

	anIceWorkingCopy restoreOldPackageNames ifTrue: [ diff := nil ]
]

{ #category : 'accessing' }
IceCheckoutStrategy >> workingCopy [
	
	^ self repository workingCopy
]
