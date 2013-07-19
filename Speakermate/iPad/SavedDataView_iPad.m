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

@implementation SavedDataView_iPad

@synthesize header, recordsArray;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.navigationItem.title = header;
    /*
    self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStylePlain target:self action:nil];
    [self.navigationItem setBackBarButtonItem:backButtonItem];
    */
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
    [self dismissModalViewControllerAnimated:YES];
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
    
    NSString *audioRecordPath = [recordsArray objectAtIndex:indexPath.row];
    
    NSString *nameText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:1] componentsSeparatedByString:@"_"] objectAtIndex:0];
    NSString *dateText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"_2"] objectAtIndex:1] componentsSeparatedByString:@"-"] objectAtIndex:0];
    NSString *fixedDateText = [NSString stringWithFormat:@"%@%@", @"2", dateText];
    NSString *durationText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"-"] objectAtIndex:1] componentsSeparatedByString:@".wav"] objectAtIndex:0];
    
    
    NSDateFormatter *dateFormat = [[NSDateFormatter alloc] init];
    [dateFormat setDateFormat:@"yyyyMMddHHmmss"];
    NSDate *dateFormated = [dateFormat dateFromString:fixedDateText];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    //[dateFormatter setDateFormat:@"yyyy-MM-dd, HH:mm"];
    [dateFormatter setDateStyle:NSDateFormatterLongStyle];
    [dateFormatter setTimeStyle:NSDateFormatterShortStyle];
    NSString *formattedDateString = [NSString stringWithFormat:@"%@", [dateFormatter stringFromDate:dateFormated]];
    
    
    [cell setTitle:nameText];
    [cell setSavedDate:formattedDateString];
    [cell setSavedDuration:durationText];
    
	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    AudioServicesPlaySystemSound(0x450);
    
    [recordsTable deselectRowAtIndexPath:[recordsTable indexPathForSelectedRow] animated:YES];
    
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
    navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
    [self presentModalViewController:navigationController animated:YES];
    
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

- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}



@end
