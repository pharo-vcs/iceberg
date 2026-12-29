Class {
	#name : 'IceTipWorkingCopyBrowserTest',
	#superclass : 'IceAbstractTestCase',
	#instVars : [
		'presenter'
	],
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'testing' }
IceTipWorkingCopyBrowserTest class >> isAbstract [

	^ self name = #IceTipWorkingCopyBrowserTest 
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserTest >> contextMenuForIndex: index [

	presenter packagesTable selectIndex: index.
	^ presenter packagesTable actions.
]

{ #category : 'running' }
IceTipWorkingCopyBrowserTest >> setUp [

	super setUp.

	presenter := IceTipWorkingCopyBrowser onRepository: self repository.
	presenter open
]

{ #category : 'helpers' }
IceTipWorkingCopyBrowserTest >> statusLabelShowing: aString [

	^ presenter statusBar presenters detect: [ :each | each class = SpLabelPresenter and: [ each label = aString ] ]
]

{ #category : 'running' }
IceTipWorkingCopyBrowserTest >> tearDown [

	presenter ifNotNil: [ 
		presenter hasWindow ifTrue: [ presenter window close ] ].
	super tearDown
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserTest >> testBrowseRepositoryVersionOfNewPackageInforms [

	| command |
	self workingCopy addPackageNamed: self packageName2.
	presenter refresh.
	presenter packagesTable selectItem: (presenter packagesTable items detect: [ :each | each name = self packageName2 ]).
	command := presenter packagesTable actions allCommands detect: [ :each | each name = 'Browse this version in Monticello' ].

	self
		should: [ command execute ]
		raise: InformativeNotification
		whoseDescriptionIncludes: self packageName2
		description: 'The message must name the package'
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserTest >> testItemsHasContextMenu [

	| menu |
	
	menu := self contextMenuForIndex: 1.
	self assert: menu isNotNil.
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserTest >> testPackageHasBrowseRepositoryVersionOption [

	| menu |
	
	menu := self contextMenuForIndex: 1.
	self assert: (menu allCommands anySatisfy: [ :e | e name = 'Browse this version in Monticello' ])
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserTest >> testPackageIsShownInList [

	self assert: (presenter packagesTable items anySatisfy: [ :each | each name = self packageName1 ])
]
