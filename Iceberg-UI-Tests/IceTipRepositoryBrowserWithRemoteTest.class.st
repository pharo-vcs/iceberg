Class {
	#name : 'IceTipRepositoryBrowserWithRemoteTest',
	#superclass : 'IceTipRepositoryBrowserTest',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'running' }
IceTipRepositoryBrowserWithRemoteTest >> newFixture [
	^ IceWithRemoteFixture inGit
]

{ #category : 'running' }
IceTipRepositoryBrowserWithRemoteTest >> setUp [

	super setUp.
	presenter := IceTipRepositoryBrowser onRepository: self repository.
	presenter open
]

{ #category : 'running' }
IceTipRepositoryBrowserWithRemoteTest >> tearDown [
	presenter ifNotNil: [ "super tearDown" presenter window close ].
	super tearDown.
]

{ #category : 'tests' }
IceTipRepositoryBrowserWithRemoteTest >> testHasFetchButtonOnTheLeft [
	self
		assert:
			(presenter toolbar leftItems
				anySatisfy: [ :aButton | aButton label = 'Fetch' ])
]

{ #category : 'tests' }
IceTipRepositoryBrowserWithRemoteTest >> testHasNoPushButtonOnTheLeftBeforeFirstCommit [
	"The fixture has a remote but no commit yet: there is nothing to push"

	self deny: (presenter toolbar leftItems anySatisfy: [ :aButton | aButton label = 'Push' ])
]

{ #category : 'tests' }
IceTipRepositoryBrowserWithRemoteTest >> testHasPullButtonOnTheLeft [
	self
		assert:
			(presenter toolbar leftItems
				anySatisfy: [ :aButton | aButton label = 'Pull' ])
]
