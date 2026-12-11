"
I am the command that opens the selected pull request in the web browser.
"
Class {
	#name : 'IceTipOpenGitHubPullRequestInBrowserCommand',
	#superclass : 'IceTipCommand',
	#category : 'Iceberg-Plugin-GitHub-Commands',
	#package : 'Iceberg-Plugin-GitHub',
	#tag : 'Commands'
}

{ #category : 'defaults' }
IceTipOpenGitHubPullRequestInBrowserCommand class >> defaultDescription [

	^ 'Open the Pull Request in your default web browser'
]

{ #category : 'defaults' }
IceTipOpenGitHubPullRequestInBrowserCommand class >> defaultName [

	^ 'Open pull request in GitHub.com'
]

{ #category : 'testing' }
IceTipOpenGitHubPullRequestInBrowserCommand >> canBeExecuted [

	^ self hasSelectedItem
]

{ #category : 'executing' }
IceTipOpenGitHubPullRequestInBrowserCommand >> execute [

	WebBrowser openOn: self item htmlUrl
]
