//
//  VoteResultView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 20.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "VoteResultView_iPad.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation VoteResultView_iPad
@synthesize voteResultsArray, numberOfListenersCount, broadcastTitleString, delegate;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad]; 
        
    self.navigationItem.title = SMLocalizedString(@"Voting results", nil);
    
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    
    if (IS_NOT_IOS7) {
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStylePlain target:self action:nil];
    self.navigationItem.backBarButtonItem = backButtonItem;
    }
    UIBarButtonItem *shareButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-share.png"] style:UIBarButtonItemStylePlain target:self action:@selector(share)];
    
    self.navigationItem.rightBarButtonItem = shareButtonItem;
    self.navigationItem.rightBarButtonItem.enabled = NO;
    
    voteResultTable.backgroundColor = [UIColor clearColor];
    
    voteDetailsView_iPad = [[VoteDetailsView_iPad alloc] initWithNibName:@"VoteDetailsView_iPad" bundle:[NSBundle mainBundle]];
    
}

- (void) viewWillAppear: (BOOL) animated
{
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    self.preferredContentSize = CGSizeMake(320, 420);
    if ([voteResultsArray count] >0) {
        self.navigationItem.rightBarButtonItem.enabled = YES;
    }
    
    [self scrollToBottom];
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
    [voteObject setObject:[NSNumber numberWithInt:(int)votingID] forKey:@"votingID"];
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
}

-(void) updateVote:(NSDictionary *) newAnswer
{
    NSInteger currentVoteID = [[newAnswer objectForKey:@"votingID" ] integerValue];
    ////NSLog(@"recieved voting id: %i", currentVoteID);
    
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
    
    [currentVoting setObject:[NSNumber numberWithInt:(int)[answers count]] forKey:@"answersCount"];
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
    
    if ([answers count] == numberOfListenersCount)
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
    
    sharing = [[Sharing alloc]  init];
    sharing.broadcastTitleString = broadcastTitleString;
    
    UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:SMLocalizedString(@"Export all votings results", nil)
                                                             delegate:self
                                                    cancelButtonTitle:SMLocalizedString(@"Cancel", nil)
                                               destructiveButtonTitle:nil
                                                    otherButtonTitles:SMLocalizedString(@"Send by mail",nil),
                                                                      SMLocalizedString(@"Upload to Dropbox",nil), nil];
	CGRect buttonFrame = CGRectMake(25, -10, 1, 1);
    [actionSheet showFromRect: buttonFrame inView: self.view animated: YES];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    [sharing generateHTML:voteResultsArray];
    
    if (buttonIndex == 0) {
        [self checkMailClient];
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
    picker.modalPresentationStyle = UIModalPresentationFormSheet;
    //picker.navigationBar.barStyle = UIBarStyleBlack;
    
    
    // Set up recipients
    [picker setToRecipients:nil];
    [picker setCcRecipients:nil];
    [picker setBccRecipients:nil];
    
    // Set subject
    [picker setSubject:[sharing setMailSubject:SHARE_DATA_VOTING]];
    
    // Set body text
    [picker setMessageBody:[sharing setMailBody:SHARE_DATA_VOTING withAttachmentFileSize:0] isHTML:YES];
	
    if (IS_IOS7_AND_UP) {
        //picker.navigationBar.tintColor = BLUE_COLOR;
        //picker.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    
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
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.backgroundColor = [UIColor whiteColor];
    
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
    
    NSMutableDictionary *currentVoteObject = [voteResultsArray objectAtIndex:indexPath.section];
    
    if (![[currentVoteObject objectForKey:@"anonymous"] boolValue]) {
        NSArray *answers = [currentVoteObject objectForKey:@"answers"];
        //NSLog(@"answers count: %i", [answers count]);
    
        if (!voteDetailsView_iPad.voteDetailsArray) {
            voteDetailsView_iPad.voteDetailsArray = [[NSArray alloc] init];
        }
        voteDetailsView_iPad.voteDetailsArray = answers;
        voteDetailsView_iPad.answerType = [[currentVoteObject objectForKey:@"answerType"] boolValue];
    
        [self.navigationController pushViewController:voteDetailsView_iPad animated:YES];
        [voteDetailsView_iPad.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
        [voteDetailsView_iPad reloadData:answers];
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
        [voteResultTable reloadData];
    }
}


@end
