//
//  VoteDetailsView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 09.06.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellVoteDetails.h"
#import "LocalizationSystem.h"

@interface VoteDetailsView_iPhone : UIViewController <UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource>
{
    NSArray *answerTypeArray;
    NSArray *answerColorArray;
    NSArray *voteDetailsArray;
    
    NSMutableArray *yesArray;
    NSMutableArray *noArray;
    NSMutableArray *refrainArray;
    
    IBOutlet UITableView *voteDetailsTable;
    IBOutlet CellVoteDetails *cellVoteDetails;
    BOOL answerType;
    NSString *questionText;
    
}

-(void) reloadData: (NSArray *) newArray;

@property (nonatomic) BOOL answerType;
@property(nonatomic,retain) NSArray *voteDetailsArray;
@property (nonatomic, strong) NSString *questionText;

@end
