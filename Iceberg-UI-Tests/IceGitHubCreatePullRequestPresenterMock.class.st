"
I am the window that creates a pull request, without any request to GitHub: I answer the information about a repository that does not exist.
"
Class {
	#name : 'IceGitHubCreatePullRequestPresenterMock',
	#superclass : 'IceGitHubCreatePullRequestPresenter',
	#category : 'Iceberg-UI-Tests-Dialogs',
	#package : 'Iceberg-UI-Tests',
	#tag : 'Dialogs'
}

{ #category : 'private' }
IceGitHubCreatePullRequestPresenterMock >> requestBaseBranches [

	^ { { (#name -> 'main') } asDictionary }
]

{ #category : 'private' }
IceGitHubCreatePullRequestPresenterMock >> requestGitRepositoryInfo [

	^ {
		  (#ssh_url -> 'git@github.com:owner/name.git').
		  (#git_url -> 'git://github.com/owner/name.git').
		  (#full_name -> 'owner/name').
		  (#default_branch -> 'main') } asDictionary
]
