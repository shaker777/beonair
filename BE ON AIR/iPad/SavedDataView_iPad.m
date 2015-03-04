//
//  SavedDataView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 24.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "SavedDataView_iPad.h"

#include <ifaddrs.h>
#include <arpa/inet.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <net/if.h>
#include <net/if_dl.h>
#include <arpa/inet.h>
#include <ifaddrs.h>

#if ! defined(IFT_ETHER)
#define IFT_ETHER 0x6/* Ethernet CSMACD */
#endif

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation SavedDataView_iPad

@synthesize header, recordsArray;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.navigationItem.title = header;
    
    UIBarButtonItem *editButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-edit.png"] style:UIBarButtonItemStyleBordered target:self action:@selector(setEditing:)];
    self.navigationItem.rightBarButtonItem = editButtonItem;
    
    recordsTable.backgroundColor = [UIColor clearColor];
    recordsTable.separatorStyle= UITableViewCellSeparatorStyleNone;
    
    personalHotspotMode = [self activePersonalHotspot];
    
    
    
    NSArray*  recordsArray_sorted;
    recordsArray_sorted = [recordsArray sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
        NSDictionary* first_properties  = [[NSFileManager defaultManager] attributesOfItemAtPath:[NSString stringWithFormat:@"%@", obj1] error:nil];
        NSDate*       first             = [first_properties  objectForKey:NSFileModificationDate];
        NSDictionary* second_properties = [[NSFileManager defaultManager] attributesOfItemAtPath:[NSString stringWithFormat:@"%@", obj2] error:nil];
        NSDate*       second            = [second_properties objectForKey:NSFileModificationDate];
        return [second compare:first];
    }];
    
    [recordsArray removeAllObjects];
    [recordsArray addObjectsFromArray:recordsArray_sorted];
    /*
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:@"UIKeyboardWillShowNotification"
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardDidHide:)
                                                 name:@"UIKeyboardDidHideNotification"
                                               object:nil];
    
    */
}

#pragma mark -
#pragma mark METHODS


#pragma mark Check IP

- (NSString *) localWiFiIPAddress
{
    BOOL success;
    struct ifaddrs * addrs;
    const struct ifaddrs * cursor;
    NSString *address = nil;
    success = getifaddrs(&addrs) == 0;
    if (success) {
        cursor = addrs;
        while (cursor != NULL) {
            // the second test keeps from picking up the loopback address
            if (cursor->ifa_addr->sa_family == AF_INET && (cursor->ifa_flags & IFF_LOOPBACK) == 0)
            {
                NSString *name = [NSString stringWithUTF8String:cursor->ifa_name];
                if ([name isEqualToString:@"en0"]) // Wi-Fi adapter
                {
                    address = [NSString stringWithUTF8String:inet_ntoa(((struct sockaddr_in *)cursor->ifa_addr)->sin_addr)];
                    break;
                }
            }
            cursor = cursor->ifa_next;
        }
        freeifaddrs(addrs);
    }
    return address;
}

- (BOOL) activeWLAN
{
    return ([self localWiFiIPAddress] != nil);
}

- (BOOL) activePersonalHotspot
{
    CGFloat statusBarHeight = [[UIApplication sharedApplication] statusBarFrame].size.height;
    if (statusBarHeight == 40) {
        return YES;
    }
    
    // Personal hotspot is fixed to 172.20.10
    NSString* localWifiAddress = [self localWiFiIPAddress];
    return (localWifiAddress != nil && [localWifiAddress hasPrefix:@"172.20.10"]);
}



- (void)audioViewController:(AudioView_iPad *)audioViewController didAudio:(BOOL) audio
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark TextField delegate

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    //UIInterfaceOrientation orientation = [UIDevice currentDevice].orientation;
    if (UIInterfaceOrientationIsPortrait([UIDevice currentDevice].orientation)) {
        keyboardHeight = 264;
    }
    else if (UIInterfaceOrientationIsLandscape([UIDevice currentDevice].orientation)) {
        keyboardHeight = 352;
    }
    
    [UIView animateWithDuration:0.5 animations:^{
        [recordsTable setContentInset:UIEdgeInsetsMake(0, 0, keyboardHeight, 0)];
    }];
    
    [recordsTable scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:textField.tag inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:YES];

    //return;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    NSString *audioRecordPath = [recordsArray objectAtIndex:textField.tag];
    NSString *mainPath = [audioRecordPath stringByDeletingLastPathComponent];
    
    NSString *nameText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:1] componentsSeparatedByString:@"_"] objectAtIndex:0];
    NSString *dateText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"_2"] objectAtIndex:1] componentsSeparatedByString:@"-"] objectAtIndex:0];
    NSString *fixedDateText = [NSString stringWithFormat:@"%@%@", @"2", dateText];
    NSString *durationText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"-"] objectAtIndex:1] componentsSeparatedByString:@".wav"] objectAtIndex:0];
    NSString *subtype = [[audioRecordPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:0];
    
    nameText = textField.text;
    
    NSString *newAudioRecordPath = [NSString stringWithFormat:@"%@/%@__%@_%@-%@.wav",mainPath, subtype, nameText, fixedDateText, durationText];
    
    [recordsArray replaceObjectAtIndex:textField.tag withObject:newAudioRecordPath];
    [[NSFileManager defaultManager] moveItemAtPath:audioRecordPath toPath:newAudioRecordPath error:nil];
    
    //---------------------------------------------
    [textField resignFirstResponder];
    
    [UIView animateWithDuration:0.5 animations:^{
        [recordsTable setContentInset:UIEdgeInsetsMake(0, 0, 0, 0)];
    }];
    [recordsTable scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:textField.tag inSection:0] atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    
    return YES;
}
/*
- (void) keyboardWillShow:(NSNotification *)note {
    NSDictionary *userInfo = [note userInfo];
    CGSize kbSize = [[userInfo objectForKey:UIKeyboardFrameBeginUserInfoKey] CGRectValue].size;
    
    //NSLog(@"Keyboard Height: %f Width: %f", kbSize.height, kbSize.width);
    keyboardHeight = kbSize.height;
    

}

- (void) keyboardDidHide:(NSNotification *)note {
    
    // move the view back to the origin
    CGRect frame = self.view.frame;
    frame.origin.y = 0;
    
    [UIView animateWithDuration:0.3 animations:^{
        self.view.frame = frame;
    }];
}
*/

-(NSString *) formatTime:(NSUInteger) sec
{
    int null = 0;
    NSUInteger h = sec / 3600;
    NSUInteger m = (sec / 60) % 60;
    NSUInteger s = sec % 60;
    
    NSString *formattedTime;
    
    formattedTime = [NSString stringWithFormat:@"%lu:%02lu:%02lu", (unsigned long)h, (unsigned long)m, (unsigned long)s];
    if (h<10) {
        formattedTime = [NSString stringWithFormat:@"%i%lu:%02lu:%02lu", null, (unsigned long)h, (unsigned long)m, (unsigned long)s];
    }
    return formattedTime;
}

#pragma mark -
#pragma mark TABLE

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 10;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [recordsArray count];
}


// Customize the appearance of table view cells.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellRecords *cell = (CellRecords *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellRecords" owner:self options:nil];
        cell = cellRecords;
    }
    
    cell.backgroundColor = [UIColor whiteColor];
    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    
    NSString *audioRecordPath = [recordsArray objectAtIndex:indexPath.row];
    
    NSString *nameText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:1] componentsSeparatedByString:@"_"] objectAtIndex:0];
    NSString *dateText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"_2"] objectAtIndex:1] componentsSeparatedByString:@"-"] objectAtIndex:0];
    NSString *fixedDateText = [NSString stringWithFormat:@"%@%@", @"2", dateText];
    NSString *durationText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"-"] objectAtIndex:1] componentsSeparatedByString:@".wav"] objectAtIndex:0];
     NSNumber *duration = [NSNumber numberWithInteger:[durationText integerValue]];
    
    
    NSDateFormatter *dateFormat = [[NSDateFormatter alloc] init];
    [dateFormat setDateFormat:@"yyyyMMddHHmmss"];
    NSDate *dateFormated = [dateFormat dateFromString:fixedDateText];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    //[dateFormatter setDateFormat:@"yyyy-MM-dd, HH:mm"];
    [dateFormatter setDateStyle:NSDateFormatterLongStyle];
    [dateFormatter setTimeStyle:NSDateFormatterShortStyle];
    NSString *formattedDateString = [NSString stringWithFormat:@"%@", [dateFormatter stringFromDate:dateFormated]];
    
    [cell hideEditImage:YES];
    [cell setTitle:nameText];
    [cell setSavedDate:formattedDateString];
    [cell setSavedDuration:[self formatTime:[duration integerValue]]];
    [cell setTextFieldState:NO];
    [cell setTextFieldTag:(int)indexPath.row];
    
    if(self.editing) {
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        [cell hideDurationLabel:YES];
        [cell hideEditImage:NO];
        [cell setTextFieldState:YES];
    }

    
	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    AudioServicesPlaySystemSound(0x450);
    [recordsTable deselectRowAtIndexPath:[recordsTable indexPathForSelectedRow] animated:YES];
    
    if(!self.editing) {
    NSString *audioRecordPath = [recordsArray objectAtIndex:indexPath.row];
    NSString *nameText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:1] componentsSeparatedByString:@"_"] objectAtIndex:0];

    audioView = [[AudioView_iPad alloc] initWithNibName:@"AudioView_iPad" bundle:[NSBundle mainBundle]];
    audioView.delegate = self;
    audioView.header = header;
    audioView.streamNameString = nameText;
    audioView.personalHotspotMode = personalHotspotMode;
    audioView.mode = @"LISTEN_SAVED";
    audioView.streamNameString = nameText;
    audioView.soundFilePath = [recordsArray objectAtIndex:indexPath.row];
    
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:audioView];
        
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        }
        /*
        navigationController.navigationBar.titleTextAttributes=[NSDictionary dictionaryWithObjectsAndKeys:
                                                                [UIColor darkGrayColor], UITextAttributeTextColor,
                                                                [UIFont fontWithName:@"HelveticaNeue-Light" size:22], UITextAttributeFont,
                                                                [UIColor colorWithWhite:0 alpha:1],UITextAttributeTextShadowColor,
                                                                [NSValue valueWithCGSize:CGSizeMake(0.0,0.0)], UITextAttributeTextShadowOffset, nil];
        */
        navigationController.modalPresentationStyle = UIModalPresentationFormSheet;

        [self presentViewController:navigationController animated:YES completion:nil];
    }
    else {
        ////NSLog(@"Rename");
    }
}

- (IBAction)setEditing:(BOOL)editing animated:(BOOL)animated {
	if(self.editing)
	{
		[super setEditing:NO animated:animated];
		[recordsTable setEditing:NO animated:YES];
		[self.navigationItem.rightBarButtonItem setImage:[UIImage imageNamed:@"bar-button-edit.png"]];
		[self.navigationItem.rightBarButtonItem setStyle:UIBarButtonItemStylePlain];
	}
	else
	{
		[super setEditing:YES animated:animated];
		[recordsTable setEditing:YES animated:YES];
		[self.navigationItem.rightBarButtonItem setImage:[UIImage imageNamed:@"bar-button-done.png"]];
		[self.navigationItem.rightBarButtonItem setStyle:UIBarButtonItemStyleDone];
        
    }
    [self performSelector:@selector(reload) withObject:nil afterDelay:.2];
}

-(void) reload
{
    [recordsTable reloadData];
}


- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (UITableViewCellEditingStyle)tableView:(UITableView *)aTableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewCellEditingStyleDelete;
}

-(void)tableView:(UITableView*)tableView willBeginEditingRowAtIndexPath:(NSIndexPath *)indexPath {
}



- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
	
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        
        NSString *currentPath = [recordsArray objectAtIndex:indexPath.row];
        
        NSFileManager *fileManager = [NSFileManager defaultManager];
        NSError *err = nil;
        [fileManager removeItemAtPath:currentPath error:&err];
        [recordsArray removeObjectAtIndex:indexPath.row ];
        [tableView deleteRowsAtIndexPaths:[NSArray arrayWithObject:indexPath] withRowAnimation:UITableViewRowAnimationFade];
        [recordsTable reloadData];
		
    }
	
}



#pragma mark -
#pragma mark OTHER

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
	return YES;
}

- (void) dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}



@end
