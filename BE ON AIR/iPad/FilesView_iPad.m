//
//  FilesView_iPad.m
//  BE ON AIR
//
//  Created by Alexander Troitsky on 24.05.15.
//  Copyright (c) 2015 shaker@me.com. All rights reserved.
//

#import "FilesView_iPad.h"
#import "LocalizationSystem.h"

@interface FilesView_iPad ()
@property (nonatomic, strong) NSMutableArray *dataArray;

@end

@implementation FilesView_iPad

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.title = SMLocalizedString(@"Saved data",nil);
    //SMLocalizedString(@"Streams", nil),
    //SMLocalizedString(@"Voice recordings", nil),
    
    self.dataArray = [self filesArray];
    
}

-(NSMutableArray *) filesArray {
    NSMutableArray *res = [NSMutableArray new];
    NSMutableArray *streamsArray = [NSMutableArray new];
    NSMutableArray *recordsArray = [NSMutableArray new];
    NSMutableArray *otherArray = [NSMutableArray new];
    
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSArray *dirPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *docsDir = [dirPaths objectAtIndex:0];
    
    NSArray *savedFiles = [fileManager contentsOfDirectoryAtPath:docsDir error:nil];
    for (NSString *file in savedFiles) {
        NSString *fullPath = [docsDir stringByAppendingPathComponent:file];
        if ([file.pathExtension compare:@"wav" options:NSCaseInsensitiveSearch] == NSOrderedSame) {
            NSString *prefix = [[fullPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:0];
            if ([prefix isEqualToString:@"Stream"]) {
                [streamsArray addObject:fullPath];
            }
            else {
                [recordsArray addObject:fullPath];}
        }
        else {
            [otherArray addObject:fullPath];
        }
    }
    
    if (streamsArray.count>0) {
        [res addObject:streamsArray];
    }
    if (recordsArray.count>0) {
        [res addObject:recordsArray];
    }
    if (otherArray.count>0) {
        [res addObject:otherArray];
    }
    
    return res;
}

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

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

-(BOOL) standartCell:(NSIndexPath *) indexPath {
    NSArray *items = [self.dataArray objectAtIndex:indexPath.section];
    NSURL *audioRecordPath = [items objectAtIndex:indexPath.row];
    NSString *fileName = [[audioRecordPath lastPathComponent] stringByDeletingPathExtension];
    
    NSRange streamRange = [fileName rangeOfString:@"Stream" options:NSCaseInsensitiveSearch];
    NSRange recordRange = [fileName rangeOfString:@"Record" options:NSCaseInsensitiveSearch];
    NSRange firstRange = [fileName rangeOfString:@"__" options:NSCaseInsensitiveSearch];
    NSRange secondRange = [fileName rangeOfString:@"_" options:NSCaseInsensitiveSearch];
    NSRange thirdRange = [fileName rangeOfString:@"-" options:NSCaseInsensitiveSearch];
    
    if (streamRange.length>0 && firstRange.length>0 && secondRange.length>0 && thirdRange.length>0) {
        return YES;
    }
    else if (recordRange.length>0 && firstRange.length>0 && secondRange.length>0 && thirdRange.length>0) {
        return YES;}
    
    return NO;
}

#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    
    return self.dataArray.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    
    NSArray *items = [self.dataArray objectAtIndex:section];
    return items.count;
}

-(NSString * ) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    
    NSArray *items = [self.dataArray objectAtIndex:section];
    NSURL *audioRecordPath = [items objectAtIndex:0];
    NSString *fileName = [[audioRecordPath lastPathComponent] stringByDeletingPathExtension];
    
    NSRange streamRange = [fileName rangeOfString:@"Stream" options:NSCaseInsensitiveSearch];
    NSRange recordRange = [fileName rangeOfString:@"Record" options:NSCaseInsensitiveSearch];
    NSRange firstRange = [fileName rangeOfString:@"__" options:NSCaseInsensitiveSearch];
    NSRange secondRange = [fileName rangeOfString:@"_" options:NSCaseInsensitiveSearch];
    NSRange thirdRange = [fileName rangeOfString:@"-" options:NSCaseInsensitiveSearch];
    
    if (streamRange.length>0 && firstRange.length>0 && secondRange.length>0 && thirdRange.length>0) {
        return SMLocalizedString(@"Streams", nil);
    }
    else if (recordRange.length>0 && firstRange.length>0 && secondRange.length>0 && thirdRange.length>0) {
        return SMLocalizedString(@"Voice recordings", nil);}
    
    return nil;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellRecords *cell = (CellRecords *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellRecords" owner:self options:nil];
        cell = cellRecords;
    }
    
    cell.backgroundColor = [UIColor whiteColor];
    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    
    NSArray *items = [self.dataArray objectAtIndex:indexPath.section];
    NSString *audioRecordPath = [items objectAtIndex:indexPath.row];
    
    // STANDART CELL
    if ([self standartCell:indexPath]) {
        
        NSString *nameText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:1] componentsSeparatedByString:@"_"] objectAtIndex:0];
        NSString *dateText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"_2"] objectAtIndex:1] componentsSeparatedByString:@"-"] objectAtIndex:0];
        NSString *fixedDateText = [NSString stringWithFormat:@"%@%@", @"2", dateText];
        NSString *durationText = [[[[audioRecordPath.lastPathComponent componentsSeparatedByString:@"-"] objectAtIndex:1] componentsSeparatedByString:@".wav"] objectAtIndex:0];
        NSNumber *duration = [NSNumber numberWithInteger:[durationText integerValue]];
        
        
        NSDateFormatter *dateFormat = [[NSDateFormatter alloc] init];
        [dateFormat setDateFormat:@"yyyyMMddHHmmss"];
        NSDate *dateFormated = [dateFormat dateFromString:fixedDateText];
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
        [dateFormatter setDateStyle:NSDateFormatterLongStyle];
        [dateFormatter setTimeStyle:NSDateFormatterShortStyle];
        NSString *formattedDateString = [NSString stringWithFormat:@"%@", [dateFormatter stringFromDate:dateFormated]];
        
        [cell hideEditImage:YES];
        [cell setTitle:nameText];
        [cell setSavedDate:formattedDateString];
        [cell setSavedDuration:[self formatTime:[duration integerValue]]];
        [cell setTextFieldState:NO];
        [cell setTextFieldTag:(int)indexPath.row];
    }
    
    // OTHER CELL
    else {
        NSString *fileName = [[audioRecordPath lastPathComponent] stringByDeletingPathExtension];
        [cell setTitle:fileName];
        [cell setTextFieldState:NO];
        [cell hideLabels];
    }
    
    return cell;
}



// Override to support conditional editing of the table view.
- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}



// Override to support editing the table view.
- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        // Delete the row from the data source
        [tableView deleteRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationFade];
    }
}




#pragma mark - Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSArray *items = [self.dataArray objectAtIndex:indexPath.section];
    NSURL *audioRecordPath = [items objectAtIndex:indexPath.row];
    //NSLog(@"SELECTED FILE: %@",audioRecordPath);
    
    [self.delegate setFile:audioRecordPath];
    //[self.navigationController popToRootViewControllerAnimated:YES];
}


@end
