Class {
	#name : 'IceTipRepositoryBrowserTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'testing' }
IceTipRepositoryBrowserTest class >> isAbstract [

	^ self name = #IceTipRepositoryBrowserTest
]

{ #category : 'tests' }
IceTipRepositoryBrowserTest >> testHasAddRemoteButtonOnTheRight [
	self
		assert:
			(presenter toolbar rightItems
				anySatisfy: [ :aButton | aButton label = 'Add remote' ])
]

{ #category : 'tests' }
IceTipRepositoryBrowserTest >> testHasBranchButtonOnTheLeft [
	self
		assert:
			(presenter toolbar leftItems
				anySatisfy: [ :aButton | aButton label = 'Branch' ])
]

{ #category : 'tests' }
IceTipRepositoryBrowserTest >> testHasCorrectSideTreeBar [

	| rootNames |
	rootNames := presenter sidebarTree roots collect: #name.
	self assert: rootNames size equals: 3.
	self assertCollection: rootNames hasSameElements: {
		('Branches ' , self repository location pathString).
		'Remotes'.
		'Tags' }
]

{ #category : 'tests' }
IceTipRepositoryBrowserTest >> testHasHiedraHistoryBrowser [

	self assert: presenter historyPanel class equals: IceTipHiedraHistoryBrowser
]

{ #category : 'tests' }
IceTipRepositoryBrowserTest >> testHasMergeButtonOnTheLeft [
	self
		assert:
			(presenter toolbar leftItems
				anySatisfy: [ :aButton | 'Merge*' match: aButton label ])
]
