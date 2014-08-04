//
//  LanguageView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 25.07.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AudioToolbox/AudioToolbox.h>
#import "LocalizationSystem.h"
#import "CellLanguage.h"

@interface LanguageView_iPad : UIViewController <UITableViewDelegate, UITableViewDataSource> {
    
    IBOutlet UITableView    *languagesTable;
    IBOutlet CellLanguage   *cellLanguage;
    NSArray *languagesArray;
}


@end
