//
//  SavedDataView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 29.01.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SecondView_iPhone.h"
#import "CustomHeader.h"
#import "CellRecords.h"
#import <AudioToolbox/AudioToolbox.h>
#import "LocalizationSystem.h"

@interface SavedDataView_iPhone : UIViewController<UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource,SecondDelegate, UITextFieldDelegate>
{
    NSMutableArray *recordsArray;
    IBOutlet UITableView *recordsTable;
    IBOutlet CellRecords *cellRecords;
    
    NSString *header;
    SecondView_iPhone *secondViewController;
    
    BOOL personalHotspotMode;
    
}

@property (nonatomic, strong) NSString *header;
@property(nonatomic,retain) NSMutableArray *recordsArray;

@end
