//
//  VoteResultView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 29.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AudioToolbox/AudioToolbox.h>
#import "CustomHeader.h"
#import <DropboxSDK/DropboxSDK.h>
#import "MBProgressHUD.h"
#import <MessageUI/MessageUI.h>
#import <MessageUI/MFMailComposeViewController.h>
#import "CellVoteResult.h"
#import "VoteDetailsView_iPhone.h"
#import "Sharing.h"
#import "LocalizationSystem.h"

@protocol VoteResultDelegate;
@interface VoteResultView_iPhone : UIViewController <UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, DBRestClientDelegate, UITextViewDelegate, UIActionSheetDelegate, MFMailComposeViewControllerDelegate, DBRestClientDelegate>
{
    NSMutableArray          *voteResultsArray;
    IBOutlet UITableView    *voteResultTable;
    IBOutlet CellVoteResult *cellVoteResult;
    
    DBRestClient            *restClient;
    MBProgressHUD           *hud;
    
    int                     numberOfListenersCount;
    
    VoteDetailsView_iPhone  *voteDetailsView_iPhone;
    Sharing                 *sharing;
    
    NSString                *broadcastTitleString;
    
    id <VoteResultDelegate> __unsafe_unretained delegate;
}

@property(nonatomic, unsafe_unretained) id <VoteResultDelegate> delegate;
@property(nonatomic,retain)     NSMutableArray *voteResultsArray;
@property (nonatomic) int       numberOfListenersCount;
@property(nonatomic,retain)     NSString *broadcastTitleString;

- (void) createVote:(NSInteger) votingID withQuestion:(NSString*) question withAnswerType:(BOOL) answerType withAnonymous:(BOOL) anonymous;
- (void) updateVote:(NSDictionary *) newAnswer;

@end


@protocol VoteResultDelegate <NSObject>
@optional
- (void)sendVotingResultData:(NSDictionary *) newVotingResultData;
@end