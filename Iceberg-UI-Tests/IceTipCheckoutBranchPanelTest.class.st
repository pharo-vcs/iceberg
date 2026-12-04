"
I test the panel used to check out an existing branch.
"
Class {
	#name : 'IceTipCheckoutBranchPanelTest',
	#superclass : 'IceAbstractTestCase',
	#category : 'Iceberg-UI-Tests-Browsers',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Browsers'
}

{ #category : 'factory' }
IceTipCheckoutBranchPanelTest >> newFixture [

	^ IceSinglePackageFixture inGit
]

{ #category : 'tests' }
IceTipCheckoutBranchPanelTest >> testOpenOnRemoteWithoutBranch [

	| panel |
	self repository addRemote: (IceGitRemote name: 'origin' url: 'https://github.com/owner/name.git').

	panel := IceTipCheckoutBranchPanel on: (IceTipRepositoryModel on: self repository) remoteModels first.

	self assertEmpty: panel branchesList roots.
	self should: [ panel validate ] raise: IceError
]
