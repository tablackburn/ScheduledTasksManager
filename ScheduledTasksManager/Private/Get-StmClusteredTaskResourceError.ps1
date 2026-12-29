function Get-StmClusteredTaskResourceError {
    <#
    .SYNOPSIS
        Returns an error record when Resource does not match TaskType.

    .DESCRIPTION
        A resource-specific clustered task must name the cluster resource it follows.
        AnyNode and ClusterWide tasks do not take a resource. This helper returns an
        error record for either mismatch and returns nothing when the combination is valid.

    .PARAMETER TaskType
        Cluster task type that will be passed to Register-ClusteredScheduledTask.

    .PARAMETER ResourceSpecified
        True when the caller bound the Resource parameter.

    .OUTPUTS
        System.Management.Automation.ErrorRecord. Nothing when TaskType and Resource agree.

    .NOTES
        Private helper used by the clustered task cmdlets that register or re-register tasks.
        The Resource value is the cluster resource name, for example 'MyResourceName'.
    #>

    [CmdletBinding()]
    [OutputType([System.Management.Automation.ErrorRecord])]
    param (
        [Parameter(Mandatory = $true)]
        [ValidateNotNull()]
        [Microsoft.PowerShell.Cmdletization.GeneratedTypes.ScheduledTask.ClusterTaskTypeEnum]
        $TaskType,

        [Parameter(Mandatory = $true)]
        [ValidateNotNull()]
        [bool]
        $ResourceSpecified
    )

    if ($TaskType -eq 'ResourceSpecific' -and -not $ResourceSpecified) {
        $message = @(
            'The Resource parameter is required when TaskType is ResourceSpecific.'
            "Specify the cluster resource name, for example -Resource 'MyResourceName'."
        ) -join ' '
        $errorRecordParameters = @{
            Exception         = [System.ArgumentException]::new($message)
            ErrorId           = 'ResourceParameterRequired'
            ErrorCategory     = [System.Management.Automation.ErrorCategory]::InvalidArgument
            TargetObject      = $TaskType
            Message           = $message
            RecommendedAction = 'Specify -Resource with the cluster resource name.'
        }
        return New-StmError @errorRecordParameters
    }

    if ($TaskType -ne 'ResourceSpecific' -and $ResourceSpecified) {
        $message = @(
            'The Resource parameter is only valid when TaskType is ResourceSpecific.'
            'Remove -Resource for AnyNode and ClusterWide tasks.'
        ) -join ' '
        $errorRecordParameters = @{
            Exception         = [System.ArgumentException]::new($message)
            ErrorId           = 'ResourceParameterNotPermitted'
            ErrorCategory     = [System.Management.Automation.ErrorCategory]::InvalidArgument
            TargetObject      = $TaskType
            Message           = $message
            RecommendedAction = 'Remove the Resource parameter, or set TaskType to ResourceSpecific.'
        }
        return New-StmError @errorRecordParameters
    }
}
