BeforeDiscovery {
	# The analyzer runs once, during discovery, because its results decide which tests exist.
	$analyzerResults = @(Invoke-ScriptAnalyzer *)
	$analyzerScripts = @($analyzerResults.ScriptName | Get-Unique | ForEach-Object {
			@{
				Script = $_
				Issues = @($analyzerResults | Where-Object ScriptName -eq $_)
			}
		})
}

Describe 'ScriptAnalyzer' {
	Context 'Validating ScriptAnalyzer installation' {
		It 'Checking Invoke-ScriptAnalyzer exists.' {
			{ Get-Command Invoke-ScriptAnalyzer -ErrorAction Stop } | Should -Not -Throw
		}
	}
}

Describe 'ScriptAnalyzer issues found' {
	Context '<Script>' -ForEach $analyzerScripts -AllowNullOrEmptyForEach {
		# With no findings $analyzerScripts still holds one item, because ForEach-Object runs its body
		# once for $null, so this block is discovered with $Issues empty. The flag on the Context does
		# not cover a -ForEach nested inside it.
		It 'On line: <_.Line> - <_.Message>' -ForEach $Issues -AllowNullOrEmptyForEach {
			$true | Should -Be $False
		}
	}

	Context 'Checking results' {
		It 'Should have no issues' -ForEach @{ IssueCount = $analyzerResults.Count } {
			$IssueCount | Should -Be 0
		}
	}
}
