Class {
	#name : 'IceTipWorkingCopyBrowserOnUpdatedRepoTest',
	#superclass : 'IceTipWorkingCopyBrowserTest',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceTipWorkingCopyBrowserOnUpdatedRepoTest >> newFixture [
	
	^ IceSinglePackageFixture inGit
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserOnUpdatedRepoTest >> testRefreshingStatusKeepsOneRoleStyle [

	presenter statusBar model: presenter model.

	self
		assert: ((self statusLabelShowing: 'Up to date') styles select: [ :each | each beginsWith: 'ice' ]) asArray
		equals: #( 'iceNormal' )
]

{ #category : 'running' }
IceTipWorkingCopyBrowserOnUpdatedRepoTest >> testStatusBarShowsStatusOfRepository [

	self assert:
		((presenter statusBar presenters
					select: [ :e | e class = SpLabelPresenter ])
					anySatisfy: [ :aLabel | aLabel label = 'Up to date' ])
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserOnUpdatedRepoTest >> testStatusLabelHasNormalStyle [

	self assert: ((self statusLabelShowing: 'Up to date') styles includes: 'iceNormal')
]
