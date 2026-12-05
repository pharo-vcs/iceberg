Class {
	#name : 'IceTipWorkingCopyBrowserOnDetachedRepoTest',
	#superclass : 'IceTipWorkingCopyBrowserTest',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceTipWorkingCopyBrowserOnDetachedRepoTest >> newFixture [
	
	^ IceDetachedWorkingCopyFixture inGit
]

{ #category : 'running' }
IceTipWorkingCopyBrowserOnDetachedRepoTest >> testStatusBarShowsStatusOfRepository [

	self assert:
		((presenter statusBar presenters
					select: [ :e | e class = SpLabelPresenter ])
					anySatisfy: [ :aLabel | aLabel label = 'Detached Working Copy' ])
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserOnDetachedRepoTest >> testStatusLabelHasDangerStyle [

	self assert: ((self statusLabelShowing: 'Detached Working Copy') styles includes: 'iceDanger')
]

{ #category : 'tests' }
IceTipWorkingCopyBrowserOnDetachedRepoTest >> testStatusLabelIsDrawnInDangerColor [
	"A new application builds its style sheet with the classes Iceberg contributes now"

	| browser label |
	browser := IceTipWorkingCopyBrowser
		           newApplication: StPharoApplication new
		           model: (IceTipRepositoryModel on: self repository) workingCopyModel.
	browser open.
	[
		label := browser statusBar presenters detect: [ :each |
			         each class = SpLabelPresenter and: [ each label = 'Detached Working Copy' ] ].
		self assert: label adapter widget color equals: (IceTipColorPalette new colorFor: #danger) ] ensure: [ browser window close ]
]
