//
//  VoteResultView_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 29.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "VoteResultView_iPhone.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation VoteResultView_iPhone
@synthesize numberOfListenersCount, voteResultsArray, broadcastTitleString, delegate;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    self.navigationItem.title = SMLocalizedString(@"Voting results", nil);
    
    //self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    if (IS_NOT_IOS7) {
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
        self.navigationItem.backBarButtonItem = backButtonItem;
    }
    UIBarButtonItem *shareButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-share.png"] style:UIBarButtonItemStylePlain target:self action:@selector(share)];
    
    self.navigationItem.rightBarButtonItem = shareButtonItem;
    self.navigationItem.rightBarButtonItem.enabled = NO;
    
    voteResultTable.backgroundColor = [UIColor clearColor];
    /*
    if (!self.voteResultsArray) {

    self.voteResultsArray = [[NSMutableArray alloc] init];
    }
     */
    //[self.voteResultsArray addObject:@""];
    //NSLog(@"count in startup:%i", [voteResultsArray count]);
    //[self.voteResultsArray removeAllObjects];
    
    voteDetailsView_iPhone = [[VoteDetailsView_iPhone alloc] initWithNibName:@"VoteDetailsView_iPhone" bundle:[NSBundle mainBundle]];
    
    [self registerForNotifications];
    
}

- (void) viewWillAppear: (BOOL) animated
{
    if ([self.voteResultsArray count] >0) {
        self.navigationItem.rightBarButtonItem.enabled = YES;
    }
    
    [self scrollToBottom];
    //[self checker];
}

#pragma mark -
#pragma mark METHODS


-(void) scrollToBottom
{
    NSInteger p;
    if ((p = [voteResultTable numberOfSections]) > 0) {
        NSIndexPath* ip1 = [NSIndexPath indexPathForRow: 0 inSection:([voteResultTable numberOfSections]-1)];
        [voteResultTable scrollToRowAtIndexPath:ip1 atScrollPosition:UITableViewScrollPositionBottom animated:NO];
    }
}



-(void) createVote:(NSInteger) votingID withQuestion:(NSString*) question withAnswerType:(BOOL) answerType withAnonymous:(BOOL) anonymous
{
    NSMutableDictionary *voteObject = [[NSMutableDictionary alloc] init];
    [voteObject setObject:[NSNumber numberWithInteger:votingID] forKey:@"votingID"];
    [voteObject setObject:question forKey:@"question"];
    [voteObject setObject:[NSNumber numberWithBool:answerType] forKey:@"answerType"];
    [voteObject setObject:[NSNumber numberWithBool:anonymous] forKey:@"anonymous"];
    [voteObject setObject:[NSNumber numberWithBool:NO] forKey:@"finishedVoting"];
    
    NSMutableArray *answersArray = [[NSMutableArray alloc] init];
    [voteObject setObject:answersArray forKey:@"answers"];
    
    [voteObject setObject:[NSNumber numberWithInt:numberOfListenersCount] forKey:@"numberOfListeners"];


    [self.voteResultsArray addObject:voteObject];
    [voteResultTable reloadData];
    self.navigationItem.rightBarButtonItem.enabled = YES;
    [self scrollToBottom];
    [self.view setNeedsDisplay];
    
    //NSLog(@"count after create new vote:%i", [voteResultsArray count]);
    //NSLog(@"create new vote");
    
}



-(void) updateVote:(NSDictionary *) newAnswer
{
    NSInteger currentVoteID = [[newAnswer objectForKey:@"votingID" ] integerValue];
    
    // Find voting
    NSInteger position = 0;
    for (int i = 0; i<[voteResultsArray count]; i++) {
        NSDictionary *voteObject = [voteResultsArray objectAtIndex:i];
        position = [[voteObject objectForKey:@"votingID" ] integerValue];
        if (position == currentVoteID) {
            position = i;
        }
    }
        
    NSMutableDictionary *currentVoting = [voteResultsArray objectAtIndex:position];
    NSMutableArray *answers = [currentVoting objectForKey:@"answers"];
    [answers addObject:newAnswer];
    
    
    
    
    [currentVoting setObject:[NSNumber numberWithInteger:[answers count]] forKey:@"answersCount"];
    [currentVoting setObject:[NSNumber numberWithInt:numberOfListenersCount] forKey:@"numberOfListeners"];

    int yesCount = 0;
    int noCount = 0;
    int refrainCount = 0;
    
        
        for (int i = 0; i<[answers count]; i++) {
            NSDictionary *currentAnswer = [answers objectAtIndex:i];
            NSInteger answerType = [[currentAnswer objectForKey:@"answer"] integerValue];
            if (answerType == 0) {
                yesCount = yesCount+1;
                [currentVoting setObject:[NSNumber numberWithInt:yesCount] forKey:@"yesCount"];
            }
            if (answerType == 1) {
                noCount = noCount+1;
                [currentVoting setObject:[NSNumber numberWithInt:noCount] forKey:@"noCount"];
            }
            if (answerType == 2) {
                refrainCount = refrainCount+1;
                [currentVoting setObject:[NSNumber numberWithInt:refrainCount] forKey:@"refrainCount"];
            }
        }
     
    if ([answers count] == [[currentVoting objectForKey:@"numberOfListeners"] integerValue])
    {
        [currentVoting setObject:[NSNumber numberWithBool:YES] forKey:@"finishedVoting"];
        [self voteFinished:currentVoting];
    }
    
    [voteResultTable reloadData];
}

- (void) voteFinished: (NSDictionary *) currentVoting
{
    NSMutableDictionary *finishedVotingObject = [[NSMutableDictionary alloc] init];
    finishedVotingObject = [NSMutableDictionary dictionaryWithDictionary:currentVoting];
    [finishedVotingObject setObject:@"finishedVotingResult" forKey:@"id"];
    
    [self.delegate sendVotingResultData:finishedVotingObject];
}




- (void) share
{
    //AudioServicesPlaySystemSound(0x450);
    sharing = [[Sharing alloc]  init];
    sharing.broadcastTitleString = broadcastTitleString;

    UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:SMLocalizedString(@"Export all votings results", nil)
                                                             delegate:self
                                                    cancelButtonTitle:SMLocalizedString(@"Cancel", nil)
                                               destructiveButtonTitle:nil
                                                    otherButtonTitles:SMLocalizedString(@"Send by mail",nil),
                                                                      SMLocalizedString(@"Upload to Dropbox",nil), nil];
	//actionSheet.actionSheetStyle = UIActionSheetStyleBlackTranslucent;
	[actionSheet showInView:self.view];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    [sharing generateHTML:voteResultsArray];
    if (buttonIndex == 0) {
        [self checkMailClient];
    }
    else if (buttonIndex == 1) {
        [self uploadToDropbox];
    }
}


// ====================================================================================================================

#pragma mark MAIL methods
-(void) checkMailClient
{
    Class mailClass = (NSClassFromString(@"MFMailComposeViewController"));
    if (mailClass != nil){
        if ([mailClass canSendMail])
        {
            [self displayComposerSheet];
        }
        else
        {
            [self launchMailAppOnDevice];
        }
    }
}

-(void)displayComposerSheet
{
    MFMailComposeViewController *picker = [[MFMailComposeViewController alloc] init];
    picker.mailComposeDelegate = self;
    picker.navigationBar.barStyle = UIBarStyleBlack;
    
    // Set up recipients
    [picker setToRecipients:nil];
    [picker setCcRecipients:nil];
    [picker setBccRecipients:nil];
    
    // Set subject
    [picker setSubject:[sharing setMailSubject:SHARE_DATA_VOTING]];
    
    // Set body text
    [picker setMessageBody:[sharing setMailBody:SHARE_DATA_VOTING withAttachmentFileSize:0] isHTML:YES];
	
    if (IS_IOS7_AND_UP) {
        picker.navigationBar.tintColor = BLUE_COLOR;
        picker.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    /*
    picker.navigationBar.titleTextAttributes=[NSDictionary dictionaryWithObjectsAndKeys:
                                              [UIColor darkGrayColor], UITextAttributeTextColor,
                                              [UIFont fontWithName:@"HelveticaNeue-Light" size:22], UITextAttributeFont,
                                              [UIColor colorWithWhite:0 alpha:1],UITextAttributeTextShadowColor,
                                              [NSValue valueWithCGSize:CGSizeMake(0.0,0.0)], UITextAttributeTextShadowOffset, nil];
    
    */
    [self presentViewController:picker animated:YES completion:nil];
}



- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error
{
	[self dismissViewControllerAnimated:YES completion:nil];
}

-(void)launchMailAppOnDevice
{
    NSString *recipients = @"mailto:my@mail.com&subject=";
    NSString *bodytext = [sharing setMailSubject:SHARE_DATA_VOTING];
    NSString *body = [NSString stringWithFormat:@"&body=%@",bodytext];
    NSString *email = [NSString stringWithFormat:@"%@%@%@", recipients,bodytext, body];
    email = [email stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:email]];
}

// ====================================================================================================================


#pragma mark DROPBOX methods
- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (refreshDropboxInfo)
                                                 name: @"dropboxConnectedNotification"
                                               object: nil];
    
}

-(void) refreshDropboxInfo
{
    if ([[DBSession sharedSession] isLinked]) {
        [[self restClient] loadAccountInfo];
        [self uploadFile];
    }
}

- (void)uploadToDropbox {
    if (![[DBSession sharedSession] isLinked]) {
        [[DBSession sharedSession] linkFromController:self];
    }
    else
    {
        [self uploadFile];
    }
}

-(void) uploadFile
{
    // Save to file
    /*
    NSArray *paths = NSSearchPathForDirectoriesInDomains
    (NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *documentsDirectory = [paths objectAtIndex:0];
    
    NSString *fileName = [NSString stringWithFormat:@"%@/Voting-%@.html",
                          documentsDirectory, broadcastTitleString];
    NSString *generatedString = [sharing setMailBody:SHARE_DATA_VOTING withAttachmentFileSize:0];
    
    [generatedString writeToFile:fileName
              atomically:NO
                encoding:NSStringEncodingConversionAllowLossy
                   error:nil];
    */
    
    NSString *generatedString = [sharing setMailBody:SHARE_DATA_VOTING withAttachmentFileSize:0];
    NSData* voteData = [generatedString dataUsingEncoding:NSUnicodeStringEncoding];
    
    
    NSFileHandle *fileHandle = nil;
    NSString *cachePath = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) objectAtIndex:0];
    if (![[NSFileManager defaultManager] fileExistsAtPath:cachePath isDirectory:&(BOOL){0}])
        [[NSFileManager defaultManager] createDirectoryAtPath:cachePath withIntermediateDirectories:YES attributes:nil error:nil];
    NSString *filePath = [cachePath stringByAppendingPathComponent:[NSString stringWithFormat:@"Voting-%@.html", broadcastTitleString]];
    [[NSFileManager defaultManager] createFileAtPath:filePath contents:nil attributes:nil];
    [(fileHandle = [NSFileHandle fileHandleForWritingAtPath:filePath]) truncateFileAtOffset:0];
    
    if (fileHandle) [fileHandle writeData:voteData];
    
    
     NSString *localPath = filePath;
    NSString *filename = [NSString stringWithFormat:@"Voting-%@.html", broadcastTitleString];
     NSString *destDir = @"/";
     [[self restClient] uploadFile:filename toPath:destDir withParentRev:nil fromPath:localPath];
     
     hud = [MBProgressHUD showHUDAddedTo:self.navigationController.view animated:YES];
     hud.labelText = SMLocalizedString(@"Uploading...", @"Uploading...");
     
}

- (DBRestClient *)restClient {
    if (!restClient) {
        restClient =
        [[DBRestClient alloc] initWithSession:[DBSession sharedSession]];
        restClient.delegate = self;
    }
    return restClient;
}

- (void)restClient:(DBRestClient*)client uploadedFile:(NSString*)destPath
              from:(NSString*)srcPath metadata:(DBMetadata*)metadata {
    hud.labelText = SMLocalizedString(@"File uploaded successfully", nil);
    hud.customView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"checkmark.png"]];
    hud.mode = MBProgressHUDModeCustomView;
    
    [self performSelector:@selector(hideHud) withObject:nil afterDelay:3];
}

- (void)restClient:(DBRestClient*)client uploadFileFailedWithError:(NSError*)error {
    ////NSLog(@"File upload failed with error - %@", error);
    hud.labelText = SMLocalizedString(@"File upload failed", nil);
    
    [self performSelector:@selector(hideHud) withObject:nil afterDelay:3];
}

- (void)restClient:(DBRestClient*)client loadedAccountInfo:(DBAccountInfo*)info
{
    ////NSLog(@"UserID: %@", [info displayName]);
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"dropboxConnected"];
    [[NSUserDefaults standardUserDefaults] setObject:[info displayName] forKey:@"dropboxUser"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)restClient:(DBRestClient*)client loadAccountInfoFailedWithError:(NSError*)error
{
    //NSLog(@"loadAccountInfoFailedWithError: %@", error);
}

-(void) hideHud
{
    [MBProgressHUD hideHUDForView:self.navigationController.view animated:YES];
    hud = nil;
}




#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return [voteResultsArray count];
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {

    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{

    return 10;
}


-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    
    return nil;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    return nil;
}


- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    int rowHeight =0.0f;
    
    NSMutableDictionary *currentVoteObject = [voteResultsArray objectAtIndex:indexPath.section];
    
    NSString *temp =[currentVoteObject objectForKey:@"question"];
    CGSize size = [temp   sizeWithFont:[UIFont boldSystemFontOfSize:16.0f] constrainedToSize:CGSizeMake(280, 5000) lineBreakMode:0];
    rowHeight = size.height+110;
    
    if (![[currentVoteObject objectForKey:@"answerType"] boolValue])
    {
        return rowHeight-15;
    }
    return rowHeight;
}


// Customize the appearance of table view cells.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellVoteResult *cell = (CellVoteResult *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellVoteResult" owner:self options:nil];
        cell = cellVoteResult;
    }
    
    cell.backgroundColor = [UIColor whiteColor];
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    NSMutableDictionary *currentVoteObject = [voteResultsArray objectAtIndex:indexPath.section];
    
    [cell setupProgressViews];
    [cell setQuestion:[currentVoteObject objectForKey:@"question"]];
    [cell setLabels];
    
    
    if ([[currentVoteObject objectForKey:@"anonymous"] boolValue] == NO) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    
    [cell hideRefrainAnswers:[[currentVoteObject objectForKey:@"answerType"] boolValue]];
    
    [cell setVotedCounter:[[currentVoteObject objectForKey:@"answersCount"] integerValue]
           withTotalCount:[[currentVoteObject objectForKey:@"numberOfListeners"] integerValue]];
    
    [cell setCounters:[[currentVoteObject objectForKey:@"yesCount"] integerValue]
          withNoCount:[[currentVoteObject objectForKey:@"noCount"] integerValue]
     withRefrainCount:[[currentVoteObject objectForKey:@"refrainCount"] integerValue]
   withListenersCount:[[currentVoteObject objectForKey:@"numberOfListeners"] integerValue]];
    
    
    return cell;
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    //AudioServicesPlaySystemSound(0x450);
    NSMutableDictionary *currentVoteObject = [voteResultsArray objectAtIndex:indexPath.section];
    if (![[currentVoteObject objectForKey:@"anonymous"] boolValue]) {
        NSArray *answers = [currentVoteObject objectForKey:@"answers"];
       // //NSLog(@"answers count: %i", [answers count]);
        
        if (!voteDetailsView_iPhone.voteDetailsArray) {
            voteDetailsView_iPhone.voteDetailsArray = [[NSArray alloc] init];
        }
        
        voteDetailsView_iPhone.voteDetailsArray = answers;
        voteDetailsView_iPhone.answerType = [[currentVoteObject objectForKey:@"answerType"] boolValue];
        voteDetailsView_iPhone.questionText = [currentVoteObject objectForKey:@"question"];
        [self.navigationController pushViewController:voteDetailsView_iPhone animated:YES];

        [voteDetailsView_iPhone reloadData:answers];
    }
}

#pragma mark Table view deleting

- (BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath {
    return YES;
}

- (UITableViewCellEditingStyle)tableView:(UITableView *)aTableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewCellEditingStyleDelete;
}


- (void)tableView:(UITableView *)tableView commitEditingStyle:(UITableViewCellEditingStyle)editingStyle forRowAtIndexPath:(NSIndexPath *)indexPath {
	
    if (editingStyle == UITableViewCellEditingStyleDelete) {
        
        [voteResultsArray removeObjectAtIndex:indexPath.section ];
        [tableView deleteSections:[NSIndexSet indexSetWithIndex:indexPath.section] withRowAnimation:UITableViewRowAnimationFade];
        //[self refreshFilteredArray];
        [voteResultTable reloadData];
    }
}




#pragma mark -
#pragma mark OTHER

- (void) unregisterForNotifications {
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"dropboxConnectedNotification"
                                                  object: nil];
}

- (void)viewDidUnload
{
    [super viewDidUnload];
    [self unregisterForNotifications];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}


@end
