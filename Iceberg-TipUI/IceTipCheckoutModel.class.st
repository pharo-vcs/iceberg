"
I am the model of the preview before a checkout: I compute the diff of the checkout and run it with the strategy the user chose.

## Variables

### Instance variables

- **checkoutStrategy** (`IceCheckoutStrategy`): the strategy chosen.
- **checkoutStrategies** (`Collection` of `IceCheckoutStrategy`): the strategies the user can choose.
"
Class {
	#name : 'IceTipCheckoutModel',
	#superclass : 'IceTipDiffPreviewModel',
	#instVars : [
		'checkoutStrategy',
		'checkoutStrategies'
	],
	#category : 'Iceberg-TipUI-Model',
	#package : 'Iceberg-TipUI',
	#tag : 'Model'
}

{ #category : 'accessing' }
IceTipCheckoutModel >> calculateDiff [

	^ (IceCheckoutAlreadyLoadedPackages new
		   committish: self resolvedCommitish;
		   yourself) diffToLoad
]

{ #category : 'actions' }
IceTipCheckoutModel >> checkout [

	| target |
	target := self resolvedCommitish.
	checkoutStrategy
		committish: target;
		diff: self diff entity.

	target checkout: checkoutStrategy
]

{ #category : 'accessing' }
IceTipCheckoutModel >> checkoutStrategies [
	
	^ checkoutStrategies
]

{ #category : 'accessing' }
IceTipCheckoutModel >> checkoutStrategy [
	
	^ checkoutStrategy
]

{ #category : 'accessing' }
IceTipCheckoutModel >> checkoutStrategy: aStrategy [
	checkoutStrategy := aStrategy
]

{ #category : 'testing' }
IceTipCheckoutModel >> hasNewPackages [
	
	^ diffModel tree anySatisfy:[ :aNode | aNode isAddition and: [ aNode definition isPackageDefinition]]
]

{ #category : 'initialization' }
IceTipCheckoutModel >> initialize [

	super initialize.
	checkoutStrategies := IceCheckoutStrategy allStrategies.
	checkoutStrategy := checkoutStrategies first.
]

{ #category : 'actions' }
IceTipCheckoutModel >> newCheckoutAction [ 

	^ IceTipStandardAction new 
		repository: self repository;
		message: ('Checking out {1} from {2}' format: { self targetName. self repositoryName });
		onSuccessRepositoryModified;
		action: [ self checkout ];
		yourself
]

{ #category : 'accessing' }
IceTipCheckoutModel >> newPackages [

	| packageNodes |
	packageNodes := diffModel tree allChildren select: [ :aNode | 
		  aNode value isAddition and: [ aNode definition value isPackageDefinition ] ].
	
	^ packageNodes collect: [ :aNode | aNode value definition ]
]

{ #category : 'private' }
IceTipCheckoutModel >> resolvedCommitish [

	^ self commitish isUnknownCommit
		  ifTrue: [ self repository resolveCommit: self commitish ]
		  ifFalse: [ self commitish ]
]
