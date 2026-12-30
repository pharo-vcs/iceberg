"
I check how `IceTipGitHubRepositoryPanel` validates the owner and project names the user types to clone a GitHub repository.

## Design Rationale

- GitHub owner and project names cannot contain whitespace. A name with a space builds a remote URL that fails later with a misleading SSH key error, so the panel rejects such names in `IceTipGitProviderRepositoryPanel>>#validate`.
"
Class {
	#name : 'IceTipGitHubRepositoryPanelTest',
	#superclass : 'TestCase',
	#instVars : [
		'panel'
	],
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'running' }
IceTipGitHubRepositoryPanelTest >> setUp [

	super setUp.
	panel := IceTipGitHubRepositoryPanel new
]

{ #category : 'tests - errors' }
IceTipGitHubRepositoryPanelTest >> testValidateBlankProjectRaisesError [
	"Only spaces: the name is trimmed, so it is empty"

	panel userNameInputText text: 'owner'.
	panel projectNameInputText text: '   '.

	self
		should: [ panel validate ]
		raise: AssertionFailure
		withExceptionDo: [ :error | self assert: error messageText equals: 'You must enter a GitHub project name.' ]
]

{ #category : 'tests - errors' }
IceTipGitHubRepositoryPanelTest >> testValidateEmptyOwnerRaisesError [

	panel userNameInputText text: ''.
	panel projectNameInputText text: 'project'.

	self
		should: [ panel validate ]
		raise: AssertionFailure
		withExceptionDo: [ :error | self assert: error messageText equals: 'You must enter a GitHub owner (e.g. username).' ]
]

{ #category : 'tests - errors' }
IceTipGitHubRepositoryPanelTest >> testValidateEmptyProjectRaisesError [

	panel userNameInputText text: 'owner'.
	panel projectNameInputText text: ''.

	self
		should: [ panel validate ]
		raise: AssertionFailure
		withExceptionDo: [ :error | self assert: error messageText equals: 'You must enter a GitHub project name.' ]
]

{ #category : 'tests - errors' }
IceTipGitHubRepositoryPanelTest >> testValidateOwnerWithSpaceRaisesError [

	panel userNameInputText text: 'my owner'.
	panel projectNameInputText text: 'project'.

	self
		should: [ panel validate ]
		raise: AssertionFailure
		withExceptionDo: [ :error | self assert: error messageText equals: 'A GitHub owner cannot contain spaces.' ]
]

{ #category : 'tests - errors' }
IceTipGitHubRepositoryPanelTest >> testValidateProjectWithSpaceRaisesError [

	panel userNameInputText text: 'owner'.
	panel projectNameInputText text: 'my project'.

	self
		should: [ panel validate ]
		raise: AssertionFailure
		withExceptionDo: [ :error | self assert: error messageText equals: 'A GitHub project name cannot contain spaces.' ]
]
