New-ADUser `
    -Name "Enoch Adaboh" `
    -GivenName "Enoch" `
    -Surname "Adaboh" `
    -DisplayName "Enoch Adaboh" `
    -SamAccountName "eadaboh-a" `
    -Description "admin related stuff" `
    -UserPrincipalName "eadaboh-a@kaylabs.com" `
    -Email "eadaboh@kaylabs.com" `
    -Path "OU=Admins,OU=IT,OU=Domain Users,DC=kaylabs,DC=com" `
    -Title "Head of Technology" `
    -Department "IT" `
    -State "OH" `
    -Country "US" `
    -Company "Kay Comprehensive Labs" `
    -AccountPassword (ConvertTo-SecureString "Admin@Lab2024!" -AsPlainText -Force) `
    -Enabled $true


    # OU=Admins,OU=IT,OU=Domain Users,DC=kaylabs,DC=com


# rename pc 
 Rename-Computer -NewName "Win10-US-OHLT3"

 # join pc to a domain 
